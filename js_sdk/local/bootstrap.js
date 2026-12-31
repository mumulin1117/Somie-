(function () {
  "use strict";

  const controller = new AbortController();
  let pendingWelcome;

  function requiredString(value, name) {
    if (typeof value !== "string" || !value.trim()) {
      throw new Error(`[js-sdk] Missing or invalid ${name}`);
    }
    return value;
  }

  async function nativeValue(event) {
    const api = window.JS_SDK_NATIVE;
    if (!api) throw new Error("[js-sdk] Native bridge is unavailable");
    const value = await api.call(event);
    if (typeof value !== "string") throw new Error(`[js-sdk] ${event} must return a string`);
    return value;
  }

  function checkAborted() {
    if (controller.signal.aborted) throw new DOMException("Page has been left", "AbortError");
  }

  function retryDelay() {
    checkAborted();
    return new Promise((resolve, reject) => {
      const onAbort = () => {
        clearTimeout(timer);
        reject(new DOMException("Page has been left", "AbortError"));
      };
      const timer = setTimeout(() => {
        controller.signal.removeEventListener("abort", onAbort);
        resolve();
      }, 1000);
      controller.signal.addEventListener("abort", onAbort, { once: true });
    });
  }

  function logFetch(label, details) {
    try {
      window.webkit?.messageHandlers?.sdkLog?.postMessage(`${label}\n${JSON.stringify(details, null, 2)}`);
    } catch {
      // Logging is optional and must not affect fetch or retries.
    }
  }

  async function post(url, body, headers) {
    const json = JSON.stringify(body);
    // Retry network failures and non-2xx responses every second until the page is left.
    for (;;) {
      checkAborted();
      try {
        logFetch("POST request", { url, headers: Object.fromEntries(headers.entries()), body: json });
        const response = await fetch(url, {
          method: "POST", body: json, headers, signal: controller.signal,
        });
        logFetch("POST response", {
          url: response.url || url,
          status: response.status,
          contentType: response.headers.get("content-type"),
        });
        if (response.ok) return response;
        await response.body?.cancel();
      } catch (error) {
        checkAborted();
        logFetch("POST failed", { url, error: String(error) });
      }
      await retryDelay();
    }
  }

  async function requestWelcome(values) {
    const params = window.JS_SDK_CONFIG?.params;
    const welcome = params?.request?.welcome;
    const appId = requiredString(params?.appId, "params.appId");
    const url = new URL(requiredString(welcome?.url, "welcome.url"));
    if (!["https:", "http:"].includes(url.protocol)) throw new Error("[js-sdk] welcome URL must use HTTP(S)");

    const headerKeys = {};
    for (const name of ["appId", "appVersion", "deviceNo", "pushToken"]) {
      headerKeys[name] = requiredString(welcome?.headers?.[name], `welcome.headers.${name}`);
    }
    if (new Set(Object.values(headerKeys).map((key) => key.toLowerCase())).size !== 4) {
      throw new Error("[js-sdk] welcome header names must be unique");
    }
    const pushTokenKey = requiredString(welcome?.body?.pushToken, "welcome.body.pushToken");
    const urlKey = requiredString(welcome?.response?.h5Url, "welcome.response.h5Url");
    const tokenKey = requiredString(welcome?.response?.longtoken, "welcome.response.longtoken");
    const [appVersion, pushToken, deviceNo] = await Promise.all([
      values.appVersion ?? nativeValue("getAppVersion"),
      values.pushToken ?? nativeValue("getPushDeviceToken"),
      values.deviceNo ?? nativeValue("getDeviceNo"),
    ]);
    checkAborted();
    if (![appVersion, pushToken, deviceNo].every((value) => typeof value === "string")) {
      throw new Error("[js-sdk] welcome device information must contain strings");
    }

    const headers = new Headers({ "Content-Type": "application/json" });
    headers.set(headerKeys.appId, appId);
    headers.set(headerKeys.appVersion, appVersion);
    headers.set(headerKeys.deviceNo, requiredString(deviceNo, "deviceNo") + appId);
    const body = {};
    if (pushToken.trim()) {
      headers.set(headerKeys.pushToken, pushToken);
      body[pushTokenKey] = pushToken;
    }

    const response = await post(url.href, body, headers);
    const data = await response.json();
    checkAborted();
    if (!data || typeof data !== "object" || Array.isArray(data)) {
      throw new Error("[js-sdk] welcome response must be a JSON object");
    }
    const result = {
      url: requiredString(data[urlKey], `welcome response ${urlKey}`),
      ablyInfo: data[tokenKey],
    };
    const token = result.ablyInfo;
    if (!(typeof token === "string" && token.trim()) &&
        !(token && typeof token === "object" && !Array.isArray(token) && Object.keys(token).length)) {
      throw new Error(`[js-sdk] Invalid welcome response ${tokenKey}`);
    }
    logFetch("Welcome response data", { url: result.url, fields: Object.keys(data), hasAblyInfo: true });
    window.JS_SDK.welcomeResult = result;
    window.dispatchEvent(new CustomEvent("js-sdk:welcome", { detail: result }));
    return result;
  }

  window.JS_SDK = {
    welcomeResult: null,
    welcome(values = {}) {
      if (!pendingWelcome) {
        pendingWelcome = requestWelcome(values).finally(() => { pendingWelcome = undefined; });
      }
      return pendingWelcome;
    },
    async openWelcomePage(values = {}) {
      const result = await window.JS_SDK.welcome(values);
      checkAborted();
      const target = new URL(result.url);
      if (!["https:", "http:"].includes(target.protocol)) {
        throw new Error("[js-sdk] h5Url must use HTTP(S)");
      }
      const accepted = await window.JS_SDK_NATIVE.call("loadWelcomePage", { url: target.href });
      if (accepted !== true) throw new Error("[js-sdk] Native bridge did not accept the welcome URL");
      return result;
    },
    reportWelcomeError(error) {
      if (error.name === "AbortError") return;
      window.dispatchEvent(new CustomEvent("js-sdk:welcome-error", { detail: error }));
    },
  };

  function start() {
    window.JS_SDK.openWelcomePage().catch(window.JS_SDK.reportWelcomeError);
  }

  window.addEventListener("pagehide", () => controller.abort(), { once: true });
  // Wait for Quick login on the login page; start automatically after the launch page loads.
  if (document.documentElement.dataset.sdkPage !== "login") {
    if (document.readyState === "complete") start();
    else window.addEventListener("load", start, { once: true });
  }
})();
