import { Controller } from "@hotwired/stimulus";
import { Turbo } from "@hotwired/turbo-rails";

export default class extends Controller {
  static targets = ["input"];
  static values = {
    url: String,
    delay: { type: Number, default: 250 },
  };

  connect() {
    this.timeoutId = null;
    this.abortController = null;
    this.currentRequestToken = null;
    this.lastQuery = this.inputTarget.value.trim();
  }

  disconnect() {
    this.clearTimeout();
    this.abortOngoingRequest();
  }

  update() {
    const query = this.inputTarget.value.trim();
    this.handleQueryChange(query);
  }

  submit(event) {
    event.preventDefault();
    const query = this.inputTarget.value.trim();
    this.handleQueryChange(query, { immediate: true });
  }

  handleQueryChange(query, options = {}) {
    const trimmedQuery = query.trim();
    const immediate = options.immediate || trimmedQuery.length === 0;

    if (!immediate && trimmedQuery === this.lastQuery) return;

    this.lastQuery = trimmedQuery;
    this.updateHistory(trimmedQuery);
    this.clearTimeout();

    if (immediate) {
      this.performSearch(trimmedQuery);
    } else {
      this.timeoutId = window.setTimeout(
        () => this.performSearch(trimmedQuery),
        this.delayValue
      );
    }
  }

  clearTimeout() {
    if (this.timeoutId) {
      window.clearTimeout(this.timeoutId);
      this.timeoutId = null;
    }
  }

  performSearch(query) {
    this.abortOngoingRequest();

    const controller = new AbortController();
    const { signal } = controller;
    const token = Symbol("searchRequest");
    this.abortController = controller;
    this.currentRequestToken = token;

    const requestUrl = this.buildUrl(query, { includeCacheBuster: true });

    fetch(requestUrl, {
      signal,
      cache: "no-store",
      headers: {
        Accept: "text/vnd.turbo-stream.html",
        "Cache-Control": "no-cache",
      },
    })
      .then((response) => {
        if (!response.ok) {
          throw new Error(`Request failed with status ${response.status}`);
        }
        return response.text();
      })
      .then((html) => {
        if (this.currentRequestToken !== token) return;

        try {
          if (html && html.indexOf("<turbo-stream") !== -1) {
            Turbo.renderStreamMessage(html);
          } else {
            const container = document.getElementById("companies-results");
            if (container) {
              container.innerHTML = html;
            } else {
              Turbo.renderStreamMessage(html);
            }
          }
        } catch (err) {
          console.error("Error applying search response", err);
        }
      })
      .catch((error) => {
        if (error.name !== "AbortError") {
          console.error("Search request failed", error);
        }
      })
      .finally(() => {
        if (this.currentRequestToken === token) {
          this.abortController = null;
          this.currentRequestToken = null;
        }
      });
  }

  abortOngoingRequest() {
    if (this.abortController) {
      this.abortController.abort();
      this.abortController = null;
    }
    this.currentRequestToken = null;
  }

  updateHistory(query) {
    const url = this.buildUrl(query, { includeCacheBuster: false });
    if (window.location.href !== url) {
      window.history.replaceState({}, "", url);
    }
  }

  buildUrl(query, options = { includeCacheBuster: true }) {
    const baseUrl = this.urlValue || window.location.pathname;
    const url = new URL(baseUrl, window.location.origin);

    if (query.length > 0) {
      url.searchParams.set("query", query);
    } else {
      url.searchParams.delete("query");
    }

    if (options.includeCacheBuster) {
      url.searchParams.set("_ts", Date.now().toString());
    } else {
      url.searchParams.delete("_ts");
    }

    return url.toString();
  }
}
