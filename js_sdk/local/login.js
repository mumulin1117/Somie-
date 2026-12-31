(function () {
  "use strict";

  const button = document.getElementById("quickLogin");
  const spinner = document.getElementById("quickLoginSpinner");
  const status = document.getElementById("loginStatus");
  let loading = false;

  function notifyPageLoaded() {
    void window.JS_SDK_NATIVE?.call("pageLoaded").catch(() => {});
  }

  if (document.readyState === "complete") notifyPageLoaded();
  else window.addEventListener("load", notifyPageLoaded, { once: true });

  function setLoading(value) {
    loading = value;
    button.disabled = value;
    button.setAttribute("aria-busy", String(value));
    spinner.hidden = !value;
  }

  button.addEventListener("click", async () => {
    if (loading) return;
    status.textContent = "";
    setLoading(true);

    try {
      await window.JS_SDK.openWelcomePage();
      // Keep the loading state after navigation starts until the current document is replaced.
    } catch (error) {
      if (error.name === "AbortError") return;
      window.JS_SDK?.reportWelcomeError(error);
      status.textContent = "Unable to log in. Please try again.";
      setLoading(false);
    }
  });
})();
