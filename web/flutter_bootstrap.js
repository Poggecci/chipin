{{flutter_js}}
{{flutter_build_config}}

// Flutter's web input handler expects Enter's legacy keyCode. Some virtual
// keyboards report Enter by name or send a line break as an input event.
function forwardChipInEnter(event) {
  const input = event.composedPath()[0];
  if (event.isComposing || event.defaultPrevented ||
      !(input instanceof HTMLInputElement) ||
      input.readOnly || input.disabled ||
      !input.classList.contains("flt-text-editing")) return;
  event.preventDefault();
  event.stopImmediatePropagation();
  input.dispatchEvent(new KeyboardEvent("keydown", {
    key: "Enter", code: "Enter", keyCode: 13, bubbles: true, composed: true,
  }));
}

document.addEventListener("keydown", (event) => {
  if (event.key === "Enter" && event.keyCode !== 13) forwardChipInEnter(event);
}, true);
document.addEventListener("beforeinput", (event) => {
  if (event.inputType === "insertLineBreak" || event.inputType === "insertParagraph") {
    forwardChipInEnter(event);
  }
}, true);

(() => {
  const shell = document.getElementById("chipin-startup");
  const status = document.getElementById("chipin-status");
  const progress = document.getElementById("chipin-progress");
  const open = document.getElementById("chipin-open");
  const retry = document.getElementById("chipin-retry");
  const config = {
    fontFallbackBaseUrl: new URL("fallback-fonts/", document.baseURI).href,
  };
  if (shell.dataset.preferWebParagraph === "true") config.preferWebParagraph = true;

  function start() {
    open.hidden = true;
    progress.hidden = false;
    status.textContent = "Loading ChipIn…";

    function offerReload(message, failed = false) {
      status.textContent = message;
      progress.hidden = failed;
      retry.hidden = false;
    }
    const timeout = setTimeout(() => offerReload("ChipIn is taking longer to start."), 30_000);
    function failed(error) {
      clearTimeout(timeout);
      console.error("ChipIn startup failed.", error);
      offerReload("ChipIn could not start.", true);
    }
    window.addEventListener("flutter-first-frame", () => {
      clearTimeout(timeout);
      shell.remove();
    }, { once: true });
    _flutter.loader.load({
      config,
      async onEntrypointLoaded(engine) {
        status.textContent = "Starting ChipIn…";
        try {
          const runner = await engine.initializeEngine(config);
          await runner.runApp();
        } catch (error) {
          failed(error);
        }
      },
    }).catch(failed);
  }

  retry.addEventListener("click", () => location.reload());
  shell.hidden = false;
  if (shell.dataset.startOnInteraction === "true") {
    status.textContent = "Split group expenses offline.";
    progress.hidden = true;
    open.hidden = false;
    open.addEventListener("click", start, { once: true });
  } else {
    start();
  }
})();
