// Replacement for the Godot PWA service worker (index.service.worker.js).
//
// The PWA export (enabled for one build to get a fullscreen Home Screen app) installs a
// cache-first service worker. Devices that visited that build keep serving the OLD game
// from its cache, so updates never show up. Browsers re-check this file's URL on every
// visit; when they find this version it installs, deletes every cache, unregisters itself
// and reloads the open pages. After that the site is served normally from the network.
// The CI workflow copies this file over build/web/index.service.worker.js.
// Fullscreen on iOS comes from the apple-mobile-web-app-capable meta tag (export_presets.cfg
// html/head_include), not from a service worker.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => {
	event.waitUntil((async () => {
		const keys = await caches.keys();
		await Promise.all(keys.map((key) => caches.delete(key)));
		await self.registration.unregister();
		const windows = await self.clients.matchAll({ type: 'window' });
		windows.forEach((client) => client.navigate(client.url));
	})());
});
// No fetch handler: every request goes straight to the network.
