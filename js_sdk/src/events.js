(function () {
  "use strict";

  const api = window.JS_SDK_NATIVE;
  if (!api) return;
  if (location.protocol === "https:" || location.protocol === "http:") {
    const notifyPageLoaded = () => { void api.call("pageLoaded").catch(() => {}); };
    if (document.readyState === "complete") notifyPageLoaded();
    else window.addEventListener("load", notifyPageLoaded, { once: true });
  }

  const configuredEvents = window.JS_SDK_CONFIG?.params?.event;
  const actions = new Map([["close", "logout"]]);
  for (const action of ["pay", "logout", "openBrowser"]) {
    const event = configuredEvents?.[action];
    if (typeof event !== "string" || !event.trim()) continue;
    if (actions.has(event) && actions.get(event) !== action) {
      throw new Error("[js-sdk] Duplicate event name: " + event);
    }
    actions.set(event, action);
  }
  let pendingLogout;

  function requestLogout() {
    if (pendingLogout) return pendingLogout;
    pendingLogout = Promise.resolve().then(() => api.call("logout")).then((accepted) => {
      if (accepted !== true) throw new Error("Native bridge did not accept the logout request");
      return true;
    }).catch(() => {
      pendingLogout = undefined;
      return false;
    });
    return pendingLogout;
  }

  function parseEventArgs(args) {
    const values = args.length === 1
      ? (typeof args[0] === "string" ? JSON.parse(args[0]) : args[0])
      : args;
    if (!Array.isArray(values) || values.length !== 2 ||
        !values.every((value) => typeof value === "string" && value.trim())) {
      throw new Error("[js-sdk] pay/openBrowser arguments must contain two nonempty strings");
    }
    return values;
  }

  function installFlutterInterceptor(bridge) {
    let originalCallHandler = bridge.callHandler;
    function callHandler(event, ...args) {
      const action = actions.get(event);
      if (action === "logout") return requestLogout();
      if (action === "pay" || action === "openBrowser") {
        const values = parseEventArgs(args);
        const data = action === "pay"
          ? { id: values[0], code: values[1] }
          : { url: values[1] };
        return api.call(action, data);
      }
      if (typeof originalCallHandler === "function") {
        return Reflect.apply(originalCallHandler, bridge, [event, ...args]);
      }
      return Promise.reject(new Error("[js-sdk] No handler for Flutter event: " + String(event)));
    }

    // Keep intercepting the three configured events if the page or Flutter redefines callHandler.
    Object.defineProperty(bridge, "callHandler", {
      configurable: true,
      enumerable: true,
      get() { return callHandler; },
      set(value) {
        if (value !== callHandler) originalCallHandler = value;
      },
    });
    return bridge;
  }

  // Provide the Flutter entry point for page detection and calls in a standard WKWebView.
  let flutterBridge = installFlutterInterceptor(window.flutter_inappwebview || {});
  Object.defineProperty(window, "flutter_inappwebview", {
    configurable: true,
    enumerable: true,
    get() { return flutterBridge; },
    set(value) {
      if (value !== flutterBridge) flutterBridge = installFlutterInterceptor(value || {});
    },
  });
})();
