(function () {
	"use strict";

	var tokenMeta = document.querySelector('meta[name="csrf-token"]');
	if (!tokenMeta || !tokenMeta.content) return;
	var token = tokenMeta.content;

	function addToken(form) {
		if (!(form instanceof HTMLFormElement) || form.method.toLowerCase() === "get") return;
		var input = form.querySelector('input[name="csrfToken"]');
		if (!input) {
			input = document.createElement("input");
			input.type = "hidden";
			input.name = "csrfToken";
			form.appendChild(input);
		}
		input.value = token;
	}

	function addTokens() {
		document.querySelectorAll("form").forEach(addToken);
	}

	if (document.readyState === "loading") {
		document.addEventListener("DOMContentLoaded", addTokens);
	} else {
		addTokens();
	}
	document.addEventListener("submit", function (event) {
		addToken(event.target);
	}, true);
	new MutationObserver(addTokens).observe(document.documentElement, { childList: true, subtree: true });

	var nativeFetch = window.fetch;
	if (nativeFetch) {
		window.fetch = function (input, init) {
			init = init || {};
			var method = (init.method || (input && input.method) || "GET").toUpperCase();
			if (method !== "GET" && method !== "HEAD" && method !== "OPTIONS") {
				var url = new URL(typeof input === "string" ? input : input.url, window.location.href);
				if (url.origin === window.location.origin) {
					var headers = new Headers(init.headers || (input instanceof Request ? input.headers : undefined));
					headers.set("X-CSRF-Token", token);
					init.headers = headers;
				}
			}
			return nativeFetch.call(this, input, init);
		};
	}
})();
