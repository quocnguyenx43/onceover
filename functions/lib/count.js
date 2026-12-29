// Adds one to a number for today (Vietnam time). It stores nothing about the person: no address, no cookie.
// `name` is "visit", or the version of a download.
export const isBot = request => /bot|crawl|spider|slurp|preview|facebookexternalhit|headless|monitor|curl|wget|python|node|go-http/i.test(request.headers.get('User-Agent') || 'bot');

export async function count(env, name) {
  try {
    await env.DB.prepare("INSERT INTO counts VALUES (date('now', '+7 hours'), ?, 1) ON CONFLICT (day, name) DO UPDATE SET count = count + 1").bind(name).run();
  } catch (error) { console.error(error); }
}
