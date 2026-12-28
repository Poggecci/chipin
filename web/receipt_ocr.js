// Offline receipt OCR bridge powered by locally bundled Tesseract.js.
// Ported from BillSplitter (MIT License) for ChipIn.
(() => {
  let tesseractLoadPromise = null;
  let fullPageWorkerPromise = null;
  let cropWorkerPromise = null;
  let ocrQueue = Promise.resolve();

  function assetUrl(relativePath) {
    return new URL(relativePath, document.baseURI).href;
  }

  function loadTesseract() {
    if (window.Tesseract) return Promise.resolve(window.Tesseract);
    if (!tesseractLoadPromise) {
      tesseractLoadPromise = new Promise((resolve, reject) => {
        const script = document.createElement('script');
        script.src = assetUrl('tesseract/tesseract.min.js');
        script.async = true;
        script.onload = () => {
          if (window.Tesseract) {
            resolve(window.Tesseract);
          } else {
            tesseractLoadPromise = null;
            reject(new Error('Tesseract global unavailable after script load.'));
          }
        };
        script.onerror = () => {
          tesseractLoadPromise = null;
          reject(new Error('Failed to load bundled Tesseract.js.'));
        };
        document.head.appendChild(script);
      });
    }
    return tesseractLoadPromise;
  }

  function workerOptions() {
    return {
      workerPath: assetUrl('tesseract/worker.min.js'),
      corePath: assetUrl('tesseract'),
      langPath: assetUrl('tesseract/lang'),
      workerBlobURL: false,
      gzip: true,
    };
  }

  async function getFullPageWorker() {
    if (!fullPageWorkerPromise) {
      fullPageWorkerPromise = (async () => {
        const Tesseract = await loadTesseract();
        return Tesseract.createWorker('eng', 1, workerOptions());
      })();
    }
    return fullPageWorkerPromise;
  }

  async function getCropWorker() {
    if (!cropWorkerPromise) {
      cropWorkerPromise = (async () => {
        const Tesseract = await loadTesseract();
        const worker = await Tesseract.createWorker('eng', 1, workerOptions());
        await worker.setParameters({
          // Include S/s so a faint '$' (missing its vertical bar) is read as 'S'
          // instead of being forced into '5' by a digits-only whitelist.
          tessedit_char_whitelist: '0123456789.,$Ss-',
          tessedit_pageseg_mode: Tesseract.PSM.SINGLE_LINE,
        });
        return worker;
      })();
    }
    return cropWorkerPromise;
  }

  function loadImage(dataUrl) {
    return new Promise((resolve, reject) => {
      const img = new Image();
      img.onload = () => resolve(img);
      img.onerror = () => reject(new Error('Failed to decode receipt image.'));
      img.src = dataUrl;
    });
  }

  function parseAmountFromText(raw, expectDollarPrefix = false) {
    if (!raw || raw.includes('%')) return null;

    const trimmed = raw.trim();
    const hasCurrencySymbol = /[\$Ss]/.test(trimmed);

    // Handle split decimals like "$65 80" -> "65.80"
    const splitDecimal = trimmed.match(/-?[\$Ss]?(\d{1,5})\s+(\d{2})\b/);
    if (splitDecimal) {
      let dollars = splitDecimal[1];
      if (
        expectDollarPrefix &&
        !hasCurrencySymbol &&
        dollars.length >= 2 &&
        dollars.startsWith('5')
      ) {
        dollars = dollars.slice(1);
      }
      const num = parseFloat(`${dollars}.${splitDecimal[2]}`);
      if (!Number.isNaN(num)) return Math.round(num * 100) / 100;
    }

    const cleaned = trimmed.replace(/\s+/g, '').replace(/[()\$Ss]/g, '');
    if (!cleaned) return null;

    const decimalMatch = cleaned.match(/(-?)(\d+)([.,])(\d{2})/);
    if (decimalMatch) {
      const sign = decimalMatch[1];
      let dollars = decimalMatch[2];
      const cents = decimalMatch[4];
      if (
        expectDollarPrefix &&
        !hasCurrencySymbol &&
        dollars.length >= 2 &&
        dollars.startsWith('5')
      ) {
        dollars = dollars.slice(1);
      }
      const num = parseFloat(`${sign}${dollars}.${cents}`);
      if (!Number.isNaN(num)) return Math.round(num * 100) / 100;
    }

    const shortDecimal = cleaned.match(/-?\d+[.,]\d{1}/);
    if (shortDecimal) {
      const num = parseFloat(shortDecimal[0].replace(',', '.'));
      if (!Number.isNaN(num)) return Math.round(num * 100) / 100;
    }

    const intMatch = cleaned.match(/-?\d+/);
    if (intMatch) {
      const num = parseFloat(intMatch[0]);
      if (!Number.isNaN(num)) return num;
    }

    return null;
  }

  function parseStrictPriceWord(raw) {
    const trimmed = raw.trim();
    if (
      !trimmed ||
      trimmed.includes('%') ||
      trimmed.includes(':') ||
      trimmed.includes('/')
    ) {
      return null;
    }
    const cleaned = trimmed.replace(/[()]/g, '');
    const match = cleaned.match(/^-?[\$Ss]?(\d{1,5}[.,]\d{2})$/);
    if (!match) return null;
    const num = parseFloat(match[1].replace(',', '.'));
    if (Number.isNaN(num)) return null;
    const signed = cleaned.startsWith('-') ? -num : num;
    return Math.round(signed * 100) / 100;
  }

  function flattenReceiptLighting(source, sx, sy, sw, sh, targetW, targetH) {
    const workCanvas = document.createElement('canvas');
    workCanvas.width = targetW;
    workCanvas.height = targetH;
    const wCtx = workCanvas.getContext('2d', { willReadFrequently: true });
    wCtx.imageSmoothingEnabled = true;
    wCtx.imageSmoothingQuality = 'high';
    wCtx.drawImage(source, sx, sy, sw, sh, 0, 0, targetW, targetH);

    const smallW = Math.max(12, Math.round(targetW / 28));
    const smallH = Math.max(12, Math.round(targetH / 28));
    const smallCanvas = document.createElement('canvas');
    smallCanvas.width = smallW;
    smallCanvas.height = smallH;
    smallCanvas.getContext('2d').drawImage(workCanvas, 0, 0, smallW, smallH);

    const bgCanvas = document.createElement('canvas');
    bgCanvas.width = targetW;
    bgCanvas.height = targetH;
    const bCtx = bgCanvas.getContext('2d', { willReadFrequently: true });
    bCtx.imageSmoothingEnabled = true;
    bCtx.imageSmoothingQuality = 'high';
    bCtx.drawImage(smallCanvas, 0, 0, targetW, targetH);

    const fgData = wCtx.getImageData(0, 0, targetW, targetH);
    const bgData = bCtx.getImageData(0, 0, targetW, targetH).data;
    const px = fgData.data;

    for (let i = 0; i < px.length; i += 4) {
      const fgLum = 0.299 * px[i] + 0.587 * px[i + 1] + 0.114 * px[i + 2];
      const bgLum = Math.max(
        30,
        0.299 * bgData[i] + 0.587 * bgData[i + 1] + 0.114 * bgData[i + 2]
      );
      const ratio = fgLum / bgLum;
      let val = ((ratio - 0.58) / (0.96 - 0.58)) * 255;
      if (val < 0) val = 0;
      else if (val > 255) val = 255;
      const byte = val | 0;
      px[i] = byte;
      px[i + 1] = byte;
      px[i + 2] = byte;
      px[i + 3] = 255;
    }

    wCtx.putImageData(fgData, 0, 0);
    return workCanvas;
  }

  function preprocessCrop(image, box) {
    const natW = image.naturalWidth;
    const natH = image.naturalHeight;

    const padX = Math.max(0.015, box.width * 0.16);
    const padY = Math.max(0.006, box.height * 0.25);

    const sx = Math.max(0, Math.floor((box.x - padX) * natW));
    const sy = Math.max(0, Math.floor((box.y - padY) * natH));
    const ex = Math.min(natW, Math.ceil((box.x + box.width + padX) * natW));
    const ey = Math.min(natH, Math.ceil((box.y + box.height + padY) * natH));

    const sw = Math.max(8, ex - sx);
    const sh = Math.max(8, ey - sy);

    const targetHeight = Math.min(180, Math.max(84, sh * 2.5));
    const scale = targetHeight / sh;
    const dw = Math.max(16, Math.round(sw * scale));
    const dh = Math.max(16, Math.round(sh * scale));

    const border = 24;
    const canvas = document.createElement('canvas');
    canvas.width = dw + border * 2;
    canvas.height = dh + border * 2;
    const ctx = canvas.getContext('2d', { willReadFrequently: true });
    ctx.fillStyle = '#ffffff';
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    ctx.imageSmoothingEnabled = true;
    ctx.imageSmoothingQuality = 'high';
    ctx.drawImage(image, sx, sy, sw, sh, border, border, dw, dh);

    const imgData = ctx.getImageData(border, border, dw, dh);
    const data = imgData.data;
    const hist = new Int32Array(256);
    const grays = new Uint8Array(dw * dh);

    for (let i = 0, p = 0; i < data.length; i += 4, p++) {
      const lum = Math.round(
        0.299 * data[i] + 0.587 * data[i + 1] + 0.114 * data[i + 2]
      );
      grays[p] = lum;
      hist[lum]++;
    }

    const total = grays.length;
    let acc = 0;
    let low = 0;
    let high = 255;
    for (let v = 0; v < 256; v++) {
      acc += hist[v];
      if (acc >= total * 0.03 && low === 0) low = v;
      if (acc >= total * 0.85) {
        high = v;
        break;
      }
    }

    const range = Math.max(20, high - low);
    for (let i = 0, p = 0; i < data.length; i += 4, p++) {
      const val = Math.max(
        0,
        Math.min(255, Math.round(((grays[p] - low) / range) * 255))
      );
      data[i] = val;
      data[i + 1] = val;
      data[i + 2] = val;
      data[i + 3] = 255;
    }

    ctx.putImageData(imgData, border, border);
    return canvas;
  }

  function warmup() {
    getFullPageWorker().catch(() => {
      fullPageWorkerPromise = null;
    });
  }

  function scanReceiptPrices(dataUrl) {
    const task = ocrQueue.then(async () => {
      const image = await loadImage(dataUrl);
      const natW = image.naturalWidth;
      const natH = image.naturalHeight;
      if (natW === 0 || natH === 0) return '[]';

      const maxScanDim = 2200;
      const scale = Math.min(1, maxScanDim / Math.max(natW, natH));
      const scanW = Math.round(natW * scale);
      const scanH = Math.round(natH * scale);

      const flattened = flattenReceiptLighting(
        image,
        0,
        0,
        natW,
        natH,
        scanW,
        scanH
      );

      const worker = await getFullPageWorker();
      const { data } = await worker.recognize(flattened);
      const detected = [];

      for (const line of data.lines || []) {
        const lineWords = line.words || [];
        for (let i = 0; i < lineWords.length; i++) {
          const w = lineWords[i];
          let amount = parseStrictPriceWord(w.text);
          let rawText = w.text.trim();
          let conf = w.confidence;
          let x0 = w.bbox.x0;
          let y0 = w.bbox.y0;
          let x1 = w.bbox.x1;
          let y1 = w.bbox.y1;

          // Catch split decimals on the same line (e.g. "$65" followed by "80" -> $65.80)
          if (amount === null && i + 1 < lineWords.length) {
            const next = lineWords[i + 1];
            const w1Clean = w.text.trim().replace(/[()]/g, '');
            const w2Clean = next.text.trim().replace(/[()]/g, '');
            const gap = next.bbox.x0 - w.bbox.x1;
            const h = Math.max(8, w.bbox.y1 - w.bbox.y0);
            if (
              /^-?[\$Ss]?\d{1,4}[.,]?$/.test(w1Clean) &&
              /^\d{2}$/.test(w2Clean) &&
              gap >= -h * 0.2 &&
              gap <= h * 1.4
            ) {
              const digits = w1Clean.replace(/[\$Ss.,]/g, '');
              const merged = parseFloat(`${digits}.${w2Clean}`);
              if (!Number.isNaN(merged)) {
                amount = Math.round(merged * 100) / 100;
                rawText = `${w.text.trim()}.${w2Clean}`;
                conf = Math.min(w.confidence, next.confidence);
                x1 = next.bbox.x1;
                y0 = Math.min(y0, next.bbox.y0);
                y1 = Math.max(y1, next.bbox.y1);
                i++;
              }
            }
          }

          if (amount === null || conf < 25) continue;

          const labelParts = lineWords
            .slice(0, i)
            .map((lw) => lw.text.trim())
            .filter((t) => t && !/^[\$Ss]?\d+[.,]\d{2}$/.test(t));
          const label = labelParts
            .join(' ')
            .replace(/^[^a-zA-Z0-9]+/, '')
            .trim();

          detected.push({
            id: `det_${detected.length}_${x0}_${y0}`,
            amount,
            rawText,
            confidence: conf,
            box: {
              x: Math.max(0, x0 / scanW),
              y: Math.max(0, y0 / scanH),
              width: Math.max(0.01, (x1 - x0) / scanW),
              height: Math.max(0.008, (y1 - y0) / scanH),
            },
            label: label || null,
          });
        }
      }

      // Receipt-wide '$' -> '5' correction
      const dollarCount = detected.filter((d) => /[\$Ss]/.test(d.rawText)).length;
      const isDollarPrefixedReceipt =
        detected.length >= 3 && dollarCount / detected.length >= 0.4;

      if (isDollarPrefixedReceipt) {
        for (const d of detected) {
          if (!/[\$Ss]/.test(d.rawText)) {
            const m = d.rawText.replace(/[()]/g, '').match(/^5(\d+[.,]\d{2})$/);
            if (m) {
              const fixed = parseFloat(m[1].replace(',', '.'));
              if (!Number.isNaN(fixed)) {
                d.amount = Math.round(fixed * 100) / 100;
                d.rawText = `$${m[1]} (fixed from ${d.rawText})`;
              }
            }
          }
        }
      }

      return JSON.stringify(detected);
    });

    ocrQueue = task.catch(() => undefined);
    return task;
  }

  function recognizeCrop(dataUrl, x, y, width, height, expectDollarPrefix) {
    const task = ocrQueue.then(async () => {
      const image = await loadImage(dataUrl);
      const croppedCanvas = preprocessCrop(image, { x, y, width, height });
      const worker = await getCropWorker();
      const { data } = await worker.recognize(croppedCanvas);
      const rawText = (data.text || '').trim();
      const amount = parseAmountFromText(rawText, Boolean(expectDollarPrefix));
      return JSON.stringify({ amount, rawText });
    });

    ocrQueue = task.catch(() => undefined);
    return task;
  }

  window.chipinReceiptOcr = {
    warmup,
    scanReceiptPrices,
    recognizeCrop,
  };
})();
