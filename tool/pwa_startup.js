if ("serviceWorker" in navigator) {
  window.addEventListener("flutter-first-frame", () => {
    const register = () => navigator.serviceWorker
      .register(new URL("chipin-sw.js", document.baseURI), { updateViaCache: "none" })
      .catch((error) => console.warn("ChipIn could not enable offline loading.", error));
    if (typeof requestIdleCallback === "function") {
      requestIdleCallback(register, { timeout: 500 });
    } else {
      setTimeout(register, 0);
    }
  }, { once: true });
}
