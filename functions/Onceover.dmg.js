import { count, isBot } from './lib/count.js';

// Counts a download, and then gives the file.
export async function onRequestGet({ request, env, waitUntil }) {
  const range = request.headers.get('Range');
  // A download that continues after a break is not a new one.
  if ((!range || /^bytes=0-/.test(range)) && !isBot(request)) waitUntil(download(env, request.url));
  return env.ASSETS.fetch(request);
}

async function download(env, url) {
  const version = await env.ASSETS.fetch(new URL('/version.txt', url));
  await count(env, (await version.text()).trim());
}
