if ("serviceWorker" in navigator) {
  navigator.serviceWorker
    .register(new URL("chipin-sw.js", document.baseURI), { updateViaCache: "none" })
    .catch((error) => console.warn("ChipIn could not enable offline loading.", error));
}
