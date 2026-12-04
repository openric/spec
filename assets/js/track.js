/*
 * OpenRiC anonymous demand-signal tracker (client side).
 *
 * Copyright (C) 2026 Johan Pieterse / Plain Sailing iSystems. AGPL 3.0.
 *
 * Sends a tiny, anonymous beacon to the reference API so we can see what
 * content/demos are in demand and pre-empt enhancements. It carries NO personal
 * data — just an event name and a label (a path, a search term, a scenario id).
 * Form-encoded so it never triggers a CORS preflight (reliable on page unload).
 *
 * Only readers count (4 Dec 2026): a browser run by a test or crawler tool sends nothing,
 * and a page view is sent once the page has been in view for 5 seconds.
 *
 * Public API: window.openricTrack(event, label)
 *   events the beacon may send: page_view | search | wizard_started | wizard_completed
 */
(function () {
  "use strict";
  var API = "https://ric.theahg.co.za/api/ric/v1/track";

  function track(event, label) {
    try {
      var data = new URLSearchParams();
      data.set("event", String(event || ""));
      data.set("label", String(label == null ? "" : label).slice(0, 300));
      if (navigator.sendBeacon) {
        navigator.sendBeacon(API, data);
      } else {
        fetch(API, { method: "POST", body: data, keepalive: true, mode: "cors" });
      }
    } catch (e) { /* tracking is best-effort, never break the page */ }
  }

  // A browser driven by a test or crawler tool says so, and some crawlers name themselves:
  // their visits are not readers, so nothing is sent (the API filters again on its side).
  var notAReader = navigator.webdriver === true ||
    /bot|crawl|spider|slurp|headless|lighthouse|pagespeed|preview|phantom|selenium|puppeteer|playwright/i.test(navigator.userAgent || "");

  window.openricTrack = function (event, label) {
    if (!notAReader) track(event, label);
  };

  // One page view per load, sent once the page has been in view for 5 seconds:
  // a crawler that renders the page and moves on is not a reader. Path only, no query string, no referrer.
  if (notAReader) return;
  var timer = null;
  function arm() {
    if (document.visibilityState === "visible" && !timer) {
      timer = setTimeout(function () {
        document.removeEventListener("visibilitychange", seen);
        track("page_view", location.pathname);
      }, 5000);
    }
  }
  function seen() {
    if (document.visibilityState !== "visible" && timer) {
      clearTimeout(timer);
      timer = null;
    }
    arm();
  }
  document.addEventListener("visibilitychange", seen);
  arm();
})();
