import { lookup } from "node:dns/promises";
import { isIP } from "node:net";
import { Readability } from "@mozilla/readability";
import { parseHTML } from "linkedom";
import { PASTED_TEXT_MAX } from "@trip/core";

/**
 * Reads a web article's main text: a plain fetch of the page, then Mozilla Readability (the
 * engine behind Firefox's reader view) on a server-side DOM. No browser, so it runs in a normal
 * Vercel Function. Pages that need JavaScript, a login or a subscription come back with little or
 * no text; the pipeline then asks the user to paste the text instead. Paywalls are never bypassed.
 */

export class ArticleError extends Error {
  /** "unreadable": the page loaded but had too little text (paywall, login, app shell). */
  constructor(message: string, readonly kind: "unreachable" | "unreadable" | "not_html") {
    super(message);
  }
}

export type Article = {
  title: string | null;
  siteName: string | null;
  /** The article's main text, whitespace tidied, at most PASTED_TEXT_MAX characters. */
  text: string;
  /** The page's declared language, when it has one ("en", "he"). */
  language: string | null;
};

/** Less than this much text means we got a teaser, a cookie wall or an empty app shell. */
export const MIN_ARTICLE_CHARS = 800;
const MAX_HTML_BYTES = 5 * 1024 * 1024;
const MAX_REDIRECTS = 5;
const TIMEOUT_MS = 20_000;

const HEADERS = {
  "User-Agent":
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36",
  "Accept-Language": "en-US,en;q=0.9,he;q=0.8",
  Accept: "text/html,application/xhtml+xml;q=0.9,*/*;q=0.5",
};

/** True for loopback, private, link-local and other addresses a public article never lives on. */
export function isPrivateAddress(ip: string): boolean {
  const v = isIP(ip);
  if (v === 4) {
    const [a, b] = ip.split(".").map(Number);
    return (
      a === 0 || a === 10 || a === 127 || a >= 224 ||
      (a === 100 && b >= 64 && b <= 127) ||
      (a === 169 && b === 254) ||
      (a === 172 && b >= 16 && b <= 31) ||
      (a === 192 && b === 168) ||
      (a === 198 && (b === 18 || b === 19))
    );
  }
  if (v === 6) {
    const x = ip.toLowerCase();
    if (x === "::" || x === "::1") return true;
    const mapped = x.match(/^::ffff:(\d+\.\d+\.\d+\.\d+)$/);
    if (mapped) return isPrivateAddress(mapped[1]);
    return /^(fc|fd|fe8|fe9|fea|feb|ff)/.test(x);
  }
  return true;
}

/** Refuses links to this server's own network: the fetch runs with the function's access. */
async function assertPublic(url: URL): Promise<void> {
  if (url.protocol !== "https:" && url.protocol !== "http:") throw new ArticleError(`bad protocol ${url.protocol}`, "unreachable");
  if (url.port && url.port !== "80" && url.port !== "443") throw new ArticleError(`port ${url.port} not allowed`, "unreachable");
  const host = url.hostname.replace(/^\[|\]$/g, "");
  if (host === "localhost" || host.endsWith(".localhost") || host.endsWith(".internal") || host.endsWith(".local")) {
    throw new ArticleError(`host ${host} not allowed`, "unreachable");
  }
  const addresses = isIP(host) ? [{ address: host }] : await lookup(host, { all: true }).catch(() => []);
  if (addresses.length === 0) throw new ArticleError(`host ${host} did not resolve`, "unreachable");
  if (addresses.some((a) => isPrivateAddress(a.address))) throw new ArticleError(`host ${host} is private`, "unreachable");
}

/** Fetches the page, following redirects by hand so every hop is checked. */
async function fetchHtml(raw: string): Promise<{ html: string; finalUrl: string }> {
  let url = new URL(raw);
  for (let hop = 0; hop <= MAX_REDIRECTS; hop++) {
    await assertPublic(url);
    let res: Response;
    try {
      res = await fetch(url, { headers: HEADERS, redirect: "manual", signal: AbortSignal.timeout(TIMEOUT_MS) });
    } catch (e) {
      throw new ArticleError(`fetch failed: ${e instanceof Error ? e.message : String(e)}`, "unreachable");
    }
    if (res.status >= 300 && res.status < 400) {
      const next = res.headers.get("location");
      if (!next) throw new ArticleError(`redirect without location (${res.status})`, "unreachable");
      url = new URL(next, url);
      continue;
    }
    // 401/402/403 usually mean a paywall or bot wall: the user can still paste the text.
    if (!res.ok) throw new ArticleError(`http ${res.status}`, res.status === 404 || res.status >= 500 ? "unreachable" : "unreadable");
    const type = res.headers.get("content-type") ?? "";
    if (type && !/html|xml/i.test(type)) throw new ArticleError(`content-type ${type}`, "not_html");
    const declared = Number(res.headers.get("content-length") ?? 0);
    if (declared > MAX_HTML_BYTES) throw new ArticleError(`page too large: ${declared}`, "unreadable");
    const html = await res.text();
    if (html.length > MAX_HTML_BYTES) throw new ArticleError(`page too large: ${html.length}`, "unreadable");
    return { html, finalUrl: url.toString() };
  }
  throw new ArticleError("too many redirects", "unreachable");
}

/** Collapses the runs of spaces and blank lines Readability leaves behind. */
export function tidyText(text: string): string {
  return text
    .replace(/\r/g, "")
    .replace(/[ \t ]+/g, " ")
    .replace(/ *\n */g, "\n")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

/** Pulls the main article out of a page's HTML. Exported for tests. */
export function extractArticle(html: string, url: string): Article {
  const { document } = parseHTML(html);
  const lang = document.documentElement?.getAttribute("lang")?.split("-")[0]?.toLowerCase() || null;
  // Readability resolves relative links against the document's URL.
  const base = document.createElement("base");
  base.setAttribute("href", url);
  document.head?.appendChild(base);
  // textContent runs paragraphs together; a line break after each block keeps them apart.
  for (const el of document.querySelectorAll("p, h1, h2, h3, h4, h5, h6, li, br, blockquote, tr")) {
    el.appendChild(document.createTextNode("\n"));
  }
  const parsed = new Readability(document as unknown as Document, { charThreshold: 300 }).parse();
  const text = tidyText(parsed?.textContent ?? "");
  return {
    title: parsed?.title?.trim() || null,
    siteName: parsed?.siteName?.trim() || null,
    text: text.slice(0, PASTED_TEXT_MAX),
    language: parsed?.lang?.split("-")[0]?.toLowerCase() || lang,
  };
}

/** Fetches and reads one article. Throws ArticleError when there's no usable text. */
export async function readArticle(url: string): Promise<Article> {
  const { html, finalUrl } = await fetchHtml(url);
  const article = extractArticle(html, finalUrl);
  if (article.text.length < MIN_ARTICLE_CHARS) {
    throw new ArticleError(`only ${article.text.length} characters of text`, "unreadable");
  }
  return article;
}
