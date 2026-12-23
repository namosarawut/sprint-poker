'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"favicon.png": "f373e9c87f341c67eff9a075a333472d",
"canvaskit/canvaskit.js": "26eef3024dbc64886b7f48e1b6fb05cf",
"canvaskit/chromium/canvaskit.js": "b7ba6d908089f706772b2007c37e6da4",
"canvaskit/chromium/canvaskit.js.symbols": "e115ddcfad5f5b98a90e389433606502",
"canvaskit/chromium/canvaskit.wasm": "ea5ab288728f7200f398f60089048b48",
"canvaskit/skwasm.js": "ac0f73826b925320a1e9b0d3fd7da61c",
"canvaskit/canvaskit.js.symbols": "efc2cd87d1ff6c586b7d4c7083063a40",
"canvaskit/skwasm.wasm": "828c26a0b1cc8eb1adacbdd0c5e8bcfa",
"canvaskit/skwasm.js.symbols": "96263e00e3c9bd9cd878ead867c04f3c",
"canvaskit/skwasm.worker.js": "89990e8c92bcb123999aa81f7e203b1c",
"canvaskit/canvaskit.wasm": "e7602c687313cfac5f495c5eac2fb324",
"flutter_bootstrap.js": "2fbca21f089c7499c8c14af3357acb76",
"assets/NOTICES": "cd0d9b6ed483fb894d393726ac91df80",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "e986ebe42ef785b27164c36a9abc7818",
"assets/AssetManifest.bin": "69486748d62829d5f4c56cfea7635686",
"assets/FontManifest.json": "ad3808f89ef40fc3b231ecd09bf182d2",
"assets/AssetManifest.json": "02ee9e58b18d5082eed32a0d7bf750d9",
"assets/fonts/IBMPlexSansThai-SemiBold.ttf": "bf027490be7bf877954257757b85467c",
"assets/fonts/IBMPlexSansThai-Bold.ttf": "ef7977c958bf7b33ece98fbc0f7f47b7",
"assets/fonts/IBMPlexSansThai-Regular.ttf": "0b9ddeab20153563515f45e799f5cf38",
"assets/fonts/MaterialIcons-Regular.otf": "d6743c891bcbcfb3ef8ac554b942ac66",
"assets/AssetManifest.bin.json": "260569d48de5cdc8fd9edec07365354b",
"assets/assets_pase/images/5.webp": "6a585a95e137cdcd7d235f361975f5af",
"assets/assets_pase/images/3.webp": "da854cc773aceec42c33e5fe53e04033",
"assets/assets_pase/images/16.webp": "c54763dcdae951cb0c932ef2dd67653d",
"assets/assets_pase/images/9.webp": "129160ac59dc331bec6178707e2b3e48",
"assets/assets_pase/images/21.webp": "ac456721847ceb90e4ba8b441c707367",
"assets/assets_pase/images/14.webp": "faeb4339a48b3c2b806d7bb29a7cbf55",
"assets/assets_pase/images/22.webp": "6d6071764231eb60a4cc8d9aea83b63d",
"assets/assets_pase/images/20.webp": "e01a4151e8061d50fb1025c16ccb0218",
"assets/assets_pase/images/6.webp": "c80bb22154c1199d0f26dcaff1984e6c",
"assets/assets_pase/images/7.webp": "f2efe876b36375eac8998082a5f0a1dc",
"assets/assets_pase/images/25.webp": "6d7e0b1ec822fc1f39d730b583c97782",
"assets/assets_pase/images/4.webp": "1647e552abe4e5f05c291d93e60228dc",
"assets/assets_pase/images/13.webp": "995d28c2e3e5e2480c0ed47b03b3a035",
"assets/assets_pase/images/24.webp": "6c404500020589b3988026c8b0b3bc00",
"assets/assets_pase/images/12.webp": "fbd746b07f4c0e1a3fb1c5892ded6442",
"assets/assets_pase/images/18.webp": "921f11f263ecb3e1c33f68c44b4ac683",
"assets/assets_pase/images/19.webp": "6f80eb70e35e2466d3d82d002680c2c0",
"assets/assets_pase/images/1.webp": "5c7a64f1304296aabdf4ee7b6b9bce07",
"assets/assets_pase/images/10.webp": "7d8e619df1db471f907057646c79a204",
"assets/assets_pase/images/11.webp": "eca73bea88b491d720fbb67192a9c31d",
"assets/assets_pase/images/17.webp": "e983bf22d22ae78df0909bb45190e64b",
"assets/assets_pase/images/8.webp": "b606ab315744802ac382745541509828",
"assets/assets_pase/images/2.webp": "023dabbf8613d08f919d79f0ab2c3599",
"assets/assets_pase/images/23.webp": "3e379d02a5a4114fab4ba752e604716e",
"assets/assets_pase/images/15.webp": "98cbd0352f9ebb3caa86bca8821346c0",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"index.html": "331f90f5d81e1b1e000a789761a9808d",
"/": "331f90f5d81e1b1e000a789761a9808d",
"flutter.js": "4b2350e14c6650ba82871f60906437ea",
"main.dart.js": "55a744d04a51fee5e97f8b8844f3180d",
"manifest.json": "8ca14099cff5572d8d5fbead813c06ec",
"icons/Icon-512.png": "694744be3c5845a1d46652dec6262d87",
"icons/Icon-maskable-512.png": "9254021ddae152d95c85142a3d854abb",
"icons/Icon-maskable-192.png": "b3d47afa728adbc083bbef3c4a26bd10",
"icons/Icon-192.png": "f0abde320b2e2e86e0233190af1760c5",
"version.json": "9c01d576b0c920041429213b76d2ad28"};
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
