'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"flutter_bootstrap.js": "a6b86187a74c8707800cf84439ba003f",
"sitemap-signals.xml": "2581a1c700e52e5dda01c2de81cf3004",
"version.json": "a026d6ebc52a77323afb7f80b594ef25",
"favicon.ico": "f970e391c7d6fa6e2e0be9cfaf1ff632",
"main.dart.js_6.part.js": "0a56d42cb04843f1db72fa279d55edb3",
"index.html": "ccc4528cc0b6884e582eeec281d99c13",
"/": "ccc4528cc0b6884e582eeec281d99c13",
"sitemap-static.xml": "5b0ddcb0168a7270e925a2e4d16dda59",
"sitemap-screens.xml": "212aff57d5aa5a813f5eecf3758749e5",
"main.dart.js_4.part.js": "7b11c90bce4d9b2581a6647822add999",
"main.dart.js": "8ee8b08ec26c8b64d34adf1a4192f07d",
"flutter.js": "888483df48293866f9f41d3d9274a779",
"main.dart.js_5.part.js": "3b9ec36b9314bdc94b5d614dccb2ae94",
"sitemap-posts.xml": "a1e0e0caf04c56920febd27b2b2b8cc2",
"screens/carl-icahn58-activist-value/index.html": "5de4ea387ad6fc319613bb28b8b02206",
"screens/promoter-stake-increase-in-fundamentally-strong-companies/index.html": "6fe7dde89d3e36ec723140081b1dd289",
"screens/peter-lynch58-growth-at-reasonable-price-40garp41/index.html": "3d618592b51396d784fd4c8f87658193",
"screens/the-benjamin-graham-value-screener/index.html": "1603f3e196dd8ad3d4a2bcf3ec97bf63",
"screens/cigar-butt-by-warren-buffet/index.html": "9a02158b39e3735ac855405d358c117b",
"screens/oversold-stocks-as-per-rsi/index.html": "330576150ba4f23b2586828af50c2b8f",
"Logo.png": "f970e391c7d6fa6e2e0be9cfaf1ff632",
"manifest.json": "aeb8b14f095481d65860f065e78f68a0",
"sitemap.xml": "c72d3018b7c36feb2b99e1e3489d1a64",
"main.dart.js_1.part.js": "7d17bc7ece0e2779bc65cc1671521744",
"robots.txt": "b89ddefabfa0ba0189b6cae15a7c0b7a",
"main.dart.js_3.part.js": "29ffd417015eba550e0a7387870a618d",
"assets/AssetManifest.json": "fac598a6fbc5570af24372d3097e0f12",
"assets/NOTICES": "237bfad8da20bf5bc4c6bd0215b1f796",
"assets/FontManifest.json": "dc3d03800ccca4601324923c0b1d6d57",
"assets/AssetManifest.bin.json": "c17c511ee36b12f9fae5f18b67aae8d1",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "33b7d9392238c04c131b6ce224e13711",
"assets/packages/fluttertoast/assets/toastify.js": "56e2c9cedd97f10e7e5f1cebd85d53e3",
"assets/packages/fluttertoast/assets/toastify.css": "a85675050054f179444bc5ad70ffc635",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/AssetManifest.bin": "93c04d5d26cbfdff2da92c5e243405d5",
"assets/fonts/MaterialIcons-Regular.otf": "d9cdc4d408c812202df38cb1323256e1",
"assets/assets/Telegram.svg": "ba2e0e2ba3a37a7b90e277540ebbecd3",
"assets/assets/email.svg": "4ba207b36b8c7e3dbcb4c8d9c352b158",
"assets/assets/facebook.svg": "f4c2b29bd9993ed857675ad8c4d2d333",
"assets/assets/Logo.png": "fba207f68c48ebc6e97895b6fe9c63dd",
"assets/assets/Whatsapp.svg": "2cf41167a2fa25e3464e28a15662179c",
"assets/assets/google_logo.png": "401b48a701a814e980d581ac10b9cb6f",
"assets/assets/LinkedIn.svg": "0b000652cc1576118f8822cb19a6bafd",
"assets/assets/twitter.svg": "7edab1ec09d687d8aca15d85f4999ce6",
"main.dart.js_2.part.js": "23d38ea61a91004f7feff4efdef9b332",
"canvaskit/skwasm.js": "1ef3ea3a0fec4569e5d531da25f34095",
"canvaskit/skwasm_heavy.js": "413f5b2b2d9345f37de148e2544f584f",
"canvaskit/skwasm.js.symbols": "0088242d10d7e7d6d2649d1fe1bda7c1",
"canvaskit/canvaskit.js.symbols": "58832fbed59e00d2190aa295c4d70360",
"canvaskit/skwasm_heavy.js.symbols": "3c01ec03b5de6d62c34e17014d1decd3",
"canvaskit/skwasm.wasm": "264db41426307cfc7fa44b95a7772109",
"canvaskit/chromium/canvaskit.js.symbols": "193deaca1a1424049326d4a91ad1d88d",
"canvaskit/chromium/canvaskit.js": "5e27aae346eee469027c80af0751d53d",
"canvaskit/chromium/canvaskit.wasm": "24c77e750a7fa6d474198905249ff506",
"canvaskit/canvaskit.js": "140ccb7d34d0a55065fbd422b843add6",
"canvaskit/canvaskit.wasm": "07b9f5853202304d3b0749d9306573cc",
"canvaskit/skwasm_heavy.wasm": "8034ad26ba2485dab2fd49bdd786837b"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
