(function () {
  "use strict";

  const bridge = window.webkit?.messageHandlers?.sdkBridge;
  if (typeof bridge?.postMessage !== "function") return;

  let pageActive = true;
  window.addEventListener("pagehide", () => { pageActive = false; });
  window.addEventListener("pageshow", () => { pageActive = true; });

  window.JS_SDK_NATIVE = {
    async call(event, data = {}) {
      if (typeof event !== "string" || !/^[a-zA-Z]+$/.test(event)) {
        throw new Error("[js-sdk] Invalid bridge event name");
      }
      if (!pageActive) throw new DOMException("Page has been left", "AbortError");
      if (event === "pay") {
        const params = window.JS_SDK_CONFIG?.params;
        data = {
          ...data,
          verification: {
            baseURL: params?.url ?? null,
            check: params?.request?.check ?? null,
            checkBody: params?.request?.checkBody ?? null,
          },
        };
      }
      const result = await bridge.postMessage({ event, data });
      if (!pageActive) throw new DOMException("Page has been left", "AbortError");
      return result;
    },
  };
})();
