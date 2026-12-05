import { LIB_P1 } from "./lib_part1.js";
import { LIB_P2 } from "./lib_part2.js";
import { LIB_P3 } from "./lib_part3.js";
import { LIB_P4 } from "./lib_part4.js";

let cachedLib = null;

async function getLibSource() {
	if (cachedLib !== null) {
		return cachedLib;
	}
	const raw = Uint8Array.from(atob(LIB_P1 + LIB_P2 + LIB_P3 + LIB_P4), (ch) => ch.charCodeAt(0));
	const decompressed = new Response(raw).body.pipeThrough(new DecompressionStream("gzip"));
	cachedLib = await new Response(decompressed).text();
	return cachedLib;
}

function isBrowserRequest(request) {
	const fetchMode = request.headers.get("sec-fetch-mode") || "";
	const fetchDest = request.headers.get("sec-fetch-dest") || "";
	if (fetchMode !== "" || fetchDest !== "") {
		return true;
	}

	const accept = (request.headers.get("accept") || "").toLowerCase();
	if (accept.includes("text/html") || accept.includes("application/xhtml+xml")) {
		return true;
	}

	const ua = (request.headers.get("user-agent") || "").toLowerCase();
	if (ua.includes("roblox")) {
		return false;
	}
	if (
		ua.includes("mozilla/") ||
		ua.includes("chrome/") ||
		ua.includes("firefox/") ||
		ua.includes("safari/") ||
		ua.includes("edg/")
	) {
		return true;
	}

	return false;
}

function notFoundResponse() {
	return new Response("Not Found", {
		status: 404,
		headers: {
			"content-type": "text/plain; charset=utf-8",
			"cache-control": "no-store",
			"x-robots-tag": "noindex, nofollow",
		},
	});
}

export default {
	async fetch(request) {
		try {
			const url = new URL(request.url);
			const method = request.method.toUpperCase();

			if ((method !== "GET" && method !== "HEAD") || url.pathname !== "/lib") {
				console.log(JSON.stringify({ event: "not_found", method, path: url.pathname }));
				return notFoundResponse();
			}

			if (isBrowserRequest(request)) {
				console.log(JSON.stringify({ event: "blocked_browser", path: url.pathname }));
				return notFoundResponse();
			}

			const body = method === "HEAD" ? null : await getLibSource();
			console.log(JSON.stringify({ event: "served_lib", method, path: url.pathname }));
			return new Response(body, {
				status: 200,
				headers: {
					"content-type": "text/plain; charset=utf-8",
					"cache-control": "public, max-age=60",
					"x-robots-tag": "noindex, nofollow",
				},
			});
		} catch (err) {
			console.error(JSON.stringify({
				event: "request_failed",
				error: err instanceof Error ? err.message : String(err),
			}));
			return notFoundResponse();
		}
	},
};
