import { count, isBot } from './lib/count.js';

// Counts a visit, and then gives the page.
export async function onRequestGet({ request, env, waitUntil }) {
  if (!isBot(request)) waitUntil(count(env, 'visit'));
  return env.ASSETS.fetch(request);
}
