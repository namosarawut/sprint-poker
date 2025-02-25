'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"flutter_bootstrap.js": "a92a0535f320a9536e57f90125bb9001",
"version.json": "9c01d576b0c920041429213b76d2ad28",
"index.html": "62414d2f428ba0ec0a382725ac0e47af",
"/": "62414d2f428ba0ec0a382725ac0e47af",
"main.dart.js": "a8b5660705c8e615c87de7e2de1648a7",
"flutter.js": "4b2350e14c6650ba82871f60906437ea",
"favicon.png": "5dcef449791fa27946b3d35ad8803796",
"icons/Icon-192.png": "ac9a721a12bbc803b44f645561ecb1e1",
"icons/Icon-maskable-192.png": "c457ef57daa1d16f64b27b786ec2ea3c",
"icons/Icon-maskable-512.png": "301a7604d45b3e739efc881eb04896ea",
"icons/Icon-512.png": "96e752610906ba2a93c65f8abe1645f1",
"manifest.json": "16f944c4423a73008448b3113d9e7a4f",
"assets/AssetManifest.json": "2a76f4b7917b02b3d46cde4873328e88",
"assets/NOTICES": "15686925ce4b2483f1aae622acd87378",
"assets/assets_pase/images/8.png": "80dcb4722c899b924ea7e3c8de638f0e",
"assets/assets_pase/images/9.png": "c4b17ded503ba9cbc762b4c64ce3fa23",
"assets/assets_pase/images/14.png": "8609f21b32cf4e7fff7bcd9143a1b08e",
"assets/assets_pase/images/15.png": "9d37d6301806c70d133d96eaa79604e5",
"assets/assets_pase/images/17.png": "40aee4d5fc28de6d72a044546b4efd54",
"assets/assets_pase/images/16.png": "99d48db4e403f4828a5d220a38929d45",
"assets/assets_pase/images/bg_image.png": "47c0ccecfe6d976103d07c0abe46062f",
"assets/assets_pase/images/12.png": "ae7543dafcda6a027e7dfa0359cf97ad",
"assets/assets_pase/images/13.png": "d0c0ff6d2cb1b2a753f33b7f878a8f43",
"assets/assets_pase/images/11.png": "fc52eae5258d0620c275abf7bd82ef35",
"assets/assets_pase/images/10.png": "d37af2cfcd94158020e72e9c659d20ca",
"assets/assets_pase/images/21.png": "7215a53baaea29b738c7ccd825a1a8f2",
"assets/assets_pase/images/20.png": "2ba38ee98db3b575f70dbb030bb82e1d",
"assets/assets_pase/images/22.png": "74d7e3d73678854754cf04c6dbcb9697",
"assets/assets_pase/images/bloc_loading.gif": "f130a8ea40f1fbb85ddbef774c7157a6",
"assets/assets_pase/images/23.png": "2ed30bf71b72e361278039880d34da16",
"assets/assets_pase/images/18.png": "a347fd6c18370bb2689429b9774b021c",
"assets/assets_pase/images/24.png": "d83c45a5431534dca632180de6cf5c28",
"assets/assets_pase/images/25.png": "9743cb8fa3d2f870227c2d3547c11b28",
"assets/assets_pase/images/19.png": "1f6b34ff4c33cf41ddce71299537d977",
"assets/assets_pase/images/4.png": "561bf37b7a6f7dbdfc9978087637d981",
"assets/assets_pase/images/5.png": "c683b519f8ff2db57d0731a6a272cd2f",
"assets/assets_pase/images/7.png": "f902ba5ece4fb6a3b80a13bc78eddaaf",
"assets/assets_pase/images/6.png": "49949630ded68b104e3b92cbc200a2c1",
"assets/assets_pase/images/2.png": "fa31a3fb5eaaa3ab128dd346abcb1894",
"assets/assets_pase/images/3.png": "cbc24a2ace7f370c7d79141bd96079fb",
"assets/assets_pase/images/1.png": "c987970b4722f220184ae666e8a7d279",
"assets/FontManifest.json": "dc3d03800ccca4601324923c0b1d6d57",
"assets/AssetManifest.bin.json": "d567eb4f49ddeb75a5f81dbdbf765f32",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "e986ebe42ef785b27164c36a9abc7818",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/AssetManifest.bin": "ac5b89a1e3ad64bb36f2c5fb01d01cfc",
"assets/fonts/MaterialIcons-Regular.otf": "1aa9d74bf95814761e34581fceab71c5",
"canvaskit/skwasm.js": "ac0f73826b925320a1e9b0d3fd7da61c",
"canvaskit/skwasm.js.symbols": "96263e00e3c9bd9cd878ead867c04f3c",
"canvaskit/canvaskit.js.symbols": "efc2cd87d1ff6c586b7d4c7083063a40",
"canvaskit/skwasm.wasm": "828c26a0b1cc8eb1adacbdd0c5e8bcfa",
"canvaskit/chromium/canvaskit.js.symbols": "e115ddcfad5f5b98a90e389433606502",
"canvaskit/chromium/canvaskit.js": "b7ba6d908089f706772b2007c37e6da4",
"canvaskit/chromium/canvaskit.wasm": "ea5ab288728f7200f398f60089048b48",
"canvaskit/canvaskit.js": "26eef3024dbc64886b7f48e1b6fb05cf",
"canvaskit/canvaskit.wasm": "e7602c687313cfac5f495c5eac2fb324",
"canvaskit/skwasm.worker.js": "89990e8c92bcb123999aa81f7e203b1c"};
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
