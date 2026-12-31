# Native SDK resources

Install the locked build tools with `npm ci` after the first checkout.
For the initial dependency setup, use `npm install`.

| Command | Input | Output |
| --- | --- | --- |
| `npm run build:somie0` | `js_sdk/index.html` and its local scripts | `ios/Runner/somie0` |
| `npm run build:somie1` | `js_sdk/loginview.html` and its local scripts | `ios/Runner/somie1` |
| `npm run build:somie2` | `public/config.js`, `src/native-api.js`, `src/events.js` under `js_sdk` | `ios/Runner/somie2` |

The third filename is intentionally `somie2`, matching the requested name.
All outputs are standalone files without extensions, included in Runner's
Copy Bundle Resources phase. Commit them after rebuilding.

At app startup, `SomieResourceStore.shared.prepare()` decrypts and decompresses
all three files before the entry screen is created. The resulting UTF-8 strings
are cached in `SomieResourceStore.shared.contents` as `somie0`, `somie1`, and
`somie2`; no decrypted files are written to disk. `SomieWelcomeViewController`
initially loads the cached `somie0` using `loadHTMLString` and injects `somie2`
at document start in the main frame. `logout` replies `true`, then loads the
cached `somie1` through `somieAuroraFlow(somieAuroraLeaf:)`, replacing the previous WebView.

`SomieWelcomeBridge` registers the `sdkBridge` message handler. `getAppVersion`
returns `CFBundleShortVersionString`; `getPushDeviceToken` reads the String at
`SomiePushDeviceToken` in standard UserDefaults (empty when absent).
`enter` takes no parameters, replies `true`, then calls the native welcome
controller's `somieAuroraHarbor()` to switch to the retained Flutter screen. H5 can
invoke it with `window.JS_SDK_NATIVE.call("enter")`.
The app registers for remote notifications at launch. Its APNs registration
callback saves the device token as a lowercase hexadecimal String using that
same key. Notification authorization is requested only when `pageLoaded` is
received, with alert, sound, and badge options.
`getDeviceNo` reads the `SomieDeviceNo` keychain account in the
`<bundle identifier>.device` service, creating and saving a UUID when absent.
`loadWelcomePage` accepts `{ url }`, replies `true`, then asks
`SomieWelcomeViewController.somieAuroraFlow(at:)` to load that URL. Initial `somie0`
loading creates a WebView and loads its content directly, keeping the loading
indicator hidden. `somieAuroraFlow` shows the background and indicator, stops and releases the previous
WebView, removing its delegates, message handler, scripts, and view, then creates
a new WebView with the bridge and script installed before loading the URL or
the cached `somie1` content.
The background and indicator stay below the WebView. The `pageLoaded` bridge
hides both and replies `true`; the navigation delegate does not hide them.
`openBrowser` opens the supplied `{ url }` through `UIApplication.open` and
returns `{ state: "success" | "failed", url }` using the system completion result.
It also dispatches a `nativeOpenState` CustomEvent with the same object as
`event.detail` to the calling page if that WebView and navigation are still
current and attached to a window. Invalid URLs and blocked payment schemes
return `failed`, matching the Whoglo flow.
When `somie2` sends `pay`, its native API reads `JS_SDK_CONFIG.params` and adds
`verification: { baseURL, check, checkBody }` to the purchase data. The values
come from `params.url`, `params.request.check`, and `params.request.checkBody`.
The native `pay` handler posts `SomiePayRequested` with a `SomiePagePayRequest`
containing this payload and a completion callback. The coordinator registered
at app startup observes the notification and shows the shared native loading
card. Purchase notifications carry no WebView; native code consumes the passed
configuration instead of evaluating SDK JavaScript.
It passes H5 `id` to `SomiePurchaseManager` as the product ID and uses H5 `code`
as the order code. After StoreKit succeeds, it POSTs JSON to
`params.url + params.request.check`, mapping the transaction ID, Base64 receipt,
and order code to the fields configured by `request.checkBody.transactionId`,
`payload`, and `callbackResult`. It follows no HTTP redirects and retries network
errors and non-2xx responses every second until HTTP 2xx, without interpreting
the response body. Only then does it hide loading and reply `true` to H5.
StoreKit/configuration failures hide loading, show an English error toast or
the StoreKit error description, and reply `false`. `SomiePurchaseManager` itself
is unchanged. The Flutter purchase channel supports `startPurchase` with
`purchaseSucceeded` and `purchaseFailed` callbacks; the H5 restore-purchase UI,
state, callbacks, and Flutter/native restore-purchase route have been removed.
The bridge uses native Promise replies on iOS 14 and later through the
`JS_SDK_NATIVE.call` interface.

## Packaging

HTML contains its CSS, local images, and deferred script dependencies inline.
The login page reuses the H5 background and logo from `js_sdk/public/login`;
image sources and CSS image URLs are embedded as data URLs during packaging.
Scripts execute
after the page markup, in their original order. Terser removes comments and
mangles local identifiers; public bridge/config property names stay unchanged.
No source maps, intermediate files, Base64 wrappers, or separate key files ship.

Each build minifies the source, compresses it with raw DEFLATE at level 9, then
encrypts it with AES-256-GCM using a fresh random 32-byte key and 12-byte nonce.
Encryption uses Node's built-in `node:crypto`, and compression uses `node:zlib`.
The embedded key makes this self-contained resource obfuscation, not a place
to store secrets. Rebuilding unchanged sources intentionally changes the bytes.

## Binary format, version SME1

| Byte offset | Length | Value |
| --- | --- | --- |
| 0 | 4 | ASCII `SME1` |
| 4 | 1 | Kind: 0 = launch HTML, 1 = login HTML, 2 = injected JavaScript |
| 5 | 4 | Decompressed UTF-8 byte length, unsigned little-endian integer |
| 9 | 32 | AES-256 key |
| 41 | 12 | GCM nonce |
| 53 | 16 | GCM authentication tag |
| 69 | Remaining | Ciphertext containing raw DEFLATE data |

Native loading must read the resource as binary, authenticate/decrypt AES-GCM
with the first 9 bytes as additional authenticated data, decompress the result,
then decode UTF-8. HTML can then be passed to `loadHTMLString`, and the injected
JavaScript to `WKUserScript`. Loading these encrypted files directly as URLs
will not render the pages. Raw DEFLATE is compatible with Apple's
[COMPRESSION_ZLIB decoder](https://developer.apple.com/documentation/compression/compression_zlib).
