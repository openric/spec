/*
 * OpenRiC modelling wizard — data-driven, editable, open-write, branching.
 *
 * Copyright (C) 2026 Johan Pieterse / Plain Sailing iSystems. AGPL 3.0.
 *
 * Loads a scenario JSON (assets/data/scenarios/<id>.json) and walks the user
 * through modelling decisions. Each step poses a prompt and offers entity
 * choices with a "why it fits / why it doesn't" rationale; correct choices
 * reveal the "capture" (the real API calls, every field editable) and a Next
 * button. Navigation is id-based: a choice may carry `next` (a step id) so the
 * wizard BRANCHES — multiple choices can be correct and lead to different valid
 * paths. Steps with no `capture` are pure branch decisions. Creates live
 * against the (currently open) reference server. A picker (index.json) lets the
 * library grow.
 */
(function () {
  "use strict";

  var state = { scenario: null, index: [], byId: {}, current: null, trail: [], captured: {}, nextId: null, decisions: {}, edits: {} };
  var root;

  function el(tag, attrs, children) {
    var n = document.createElement(tag);
    attrs = attrs || {};
    Object.keys(attrs).forEach(function (k) {
      if (k === "class") n.className = attrs[k];
      else if (k === "html") n.innerHTML = attrs[k];
      else if (k === "text") n.textContent = attrs[k];
      else if (k.indexOf("on") === 0 && typeof attrs[k] === "function") n.addEventListener(k.slice(2), attrs[k]);
      else if (attrs[k] != null) n.setAttribute(k, attrs[k]);
    });
    (children || []).forEach(function (c) { if (c) n.appendChild(typeof c === "string" ? document.createTextNode(c) : c); });
    return n;
  }

  function isAuto(key, val) {
    return /(_id|^id)$/.test(key) || key === "relation_type"
      || (typeof val === "string" && /\{\{.*\}\}/.test(val));
  }

  function tok(v) {
    if (typeof v !== "string") return v;
    var s = v.replace(/\{\{(\w+)\.id\}\}/g, function (_, k) {
      return state.captured[k] != null ? state.captured[k] : ("{{" + k + ".id}}");
    });
    return /^\d+$/.test(s) ? parseInt(s, 10) : s;
  }

  function buildBody(call, idx) {
    if (!call.body) return null;
    var out = {};
    Object.keys(call.body).forEach(function (k) {
      var inp = document.getElementById("wiz-in-" + idx + "-" + k);
      if (inp) { var v = inp.value; out[k] = /^\d+$/.test(v) ? parseInt(v, 10) : v; }
      else { out[k] = tok(call.body[k]); }
    });
    return out;
  }

  function serverBase() {
    var v = (document.getElementById("wiz-server") || {}).value;
    return (v || state.scenario.server_default || "").replace(/\/$/, "");
  }

  // ---- navigation -------------------------------------------------------
  function stepIndex(id) { for (var i = 0; i < state.scenario.steps.length; i++) if (state.scenario.steps[i].id === id) return i; return -1; }
  function afterInArray(id) { var i = stepIndex(id); return (i >= 0 && i + 1 < state.scenario.steps.length) ? state.scenario.steps[i + 1].id : null; }
  function hasBranching() { return state.scenario.steps.some(function (s) { return (s.choices || []).some(function (c) { return c.next; }); }); }

  function goTo(id) {
    if (!id) { renderOutcome(); return; }
    state.current = id;
    state.trail.push(id);
    renderStep();
    window.scrollTo(0, 0);
  }

  // ---- chrome -----------------------------------------------------------
  function settingsPanel() {
    return el("div", { class: "wiz-settings" }, [
      el("div", { class: "wiz-settings-row" }, [
        el("label", { text: "Server" }),
        el("input", { id: "wiz-server", type: "text", value: state.scenario.server_default || "", spellcheck: "false" })
      ]),
      el("p", { class: "wiz-hint", html: "This reference server is currently <strong>open for input</strong> — no key needed. Edit any field to model your own material; the wizard creates it live. Creates only — existing records can't be edited or deleted here." })
    ]);
  }

  function scenarioPicker() {
    if (!state.index || state.index.length < 2) return null;
    var sel = el("select", { id: "wiz-pick", class: "wiz-pick", onchange: function () { location.search = "?scenario=" + this.value; } });

    // Grouped by category, in the order index.json lists them - so "Modelling
    // problems" leads, being the group that applies whatever you hold. Native
    // <optgroup>: no JS menu, correct on touch, and a screen reader announces
    // the group name with the option.
    var groups = [], byName = {};
    state.index.forEach(function (s) {
      var name = s.category || "Scenarios";
      if (!byName[name]) { byName[name] = []; groups.push(name); }
      byName[name].push(s);
    });

    groups.forEach(function (name) {
      // One unnamed group is not a grouping; skip the optgroup wrapper.
      var parent = groups.length > 1 ? el("optgroup", { label: name }) : sel;
      byName[name].forEach(function (s) {
        var o = el("option", { value: s.id }, [s.title]);
        if (s.id === state.scenario.id) o.selected = "selected";
        parent.appendChild(o);
      });
      if (parent !== sel) sel.appendChild(parent);
    });
    return el("div", { class: "wiz-pick-row" }, [
      el("label", { for: "wiz-pick", text: "📂 Choose a scenario" }),
      sel,
      el("span", { class: "wiz-pick-hint", text: state.index.length + " worked examples" })
    ]);
  }

  // Step back one. Changing your mind about an answer should not mean losing
  // the whole scenario - a branching wizard where the only way to revise is
  // "Start over" punishes exactly the exploration it is meant to encourage.
  //
  // The trail is the record of where you have been, so going back pops the
  // current step off it and re-enters the previous one. state.captured is
  // deliberately NOT rolled back: those entities were really created on a real
  // server, and pretending otherwise would be a lie about live data.
  function goBack() {
    if (state.trail.length < 2) return;
    var departed = state.trail.pop();
    delete state.decisions[departed];
    state.current = state.trail[state.trail.length - 1];
    renderStep();
    window.scrollTo(0, 0);
  }

  function backButton() {
    if (state.trail.length < 2) return null;
    return el("button", {
      class: "wiz-btn wiz-back",
      title: "Go back and choose differently",
      onclick: goBack
    }, ["← Back"]);
  }

  function progress() {
    var back = backButton();
    if (hasBranching()) {
      return el("div", { class: "wiz-progress-wrap" },
        [el("span", { class: "wiz-step-count", text: "Step " + state.trail.length })].concat(back ? [back] : []));
    }
    var total = state.scenario.steps.length, at = stepIndex(state.current);
    var bar = el("div", { class: "wiz-progress" });
    for (var i = 0; i < total; i++) bar.appendChild(el("span", { class: "wiz-dot" + (i < at ? " past" : i === at ? " now" : "") }));
    return el("div", { class: "wiz-progress-wrap" },
      [el("span", { class: "wiz-step-count", text: "Step " + (at + 1) + " of " + total }), bar].concat(back ? [back] : []));
  }

  // ---- capture (editable + live create) ---------------------------------
  // Keep edits by step, not by the transient DOM id (which is reused on each step).
  function editKey(stepId, idx, field) { return stepId + "/" + idx + "/" + field; }
  function bodyForStep(step, call, idx) {
    if (!call.body) return null;
    var body = JSON.parse(JSON.stringify(call.body));
    Object.keys(body).forEach(function (field) {
      var key = editKey(step.id, idx, field);
      if (Object.prototype.hasOwnProperty.call(state.edits, key)) body[field] = state.edits[key];
    });
    // Preserve symbolic aliases in exports; live creation uses buildBody/tok.
    return body;
  }

  function editableFields(call, idx) {
    if (!call.body) return null;
    var wrap = el("div", { class: "wiz-fields" });
    Object.keys(call.body).forEach(function (k) {
      if (isAuto(k, call.body[k])) return;
      wrap.appendChild(el("label", { class: "wiz-field" }, [
        el("span", { class: "wiz-field-key", text: k }),
        el("input", { id: "wiz-in-" + idx + "-" + k, type: "text", value: String(Object.prototype.hasOwnProperty.call(state.edits, editKey(state.current, idx, k)) ? state.edits[editKey(state.current, idx, k)] : call.body[k]),
          oninput: function () { state.edits[editKey(state.current, idx, k)] = this.value; paintBodies(state.byId[state.current]); } })
      ]));
    });
    return wrap.children.length ? wrap : null;
  }

  function preText(call, idx) { var b = buildBody(call, idx); return call.method + " " + call.path + (b ? "\n" + JSON.stringify(b, null, 2) : ""); }
  function paintBodies(step) { (step.capture || []).forEach(function (c, idx) { var pre = document.getElementById("wiz-code-" + idx); if (pre) pre.textContent = preText(c, idx); }); }

  function captureBlock(step) {
    var wrap = el("div", { class: "wiz-capture" }, [el("div", { class: "wiz-capture-head", text: "Capture — edit any field, then create it" })]);
    step.capture.forEach(function (call, idx) {
      wrap.appendChild(el("div", { class: "wiz-call" }, [
        el("p", { class: "wiz-comment", text: "// " + call.comment }),
        editableFields(call, idx),
        el("pre", { class: "wiz-code", id: "wiz-code-" + idx, text: preText(call, idx) }),
        el("div", { class: "wiz-call-result", id: "wiz-result-" + idx })
      ]));
    });
    wrap.appendChild(el("p", { class: "wiz-comment", role: "note", text:
      "Saving to the public reference service (" + REFERENCE_SERVER + ") is switched off. " +
      "The requests above are exactly what would be sent: copy them to keep your model, or point " +
      "the server field at your own OpenRiC server to create the records there." }));
    wrap.appendChild(el("div", { class: "wiz-run-row" }, [
      el("button", { class: "wiz-btn", onclick: function (ev) { copyRequests(step, ev.currentTarget); } }, ["Copy the requests"]),
      el("button", { class: "wiz-btn wiz-run", onclick: function () { runCreate(step); } }, ["Create it ▶"])
    ]));
    return wrap;
  }

  // Anonymous saving on the public reference service was switched off on
  // 14 October 2026: it wrote into a production database. The wizard no longer
  // sends creates there; anyone running their own server still can.
  var REFERENCE_SERVER = "ric.theahg.co.za";

  function copyRequests(step, btn) {
    var text = step.capture.map(function (c, idx) { return preText(c, idx); }).join("\n\n");
    var done = function () { btn.textContent = "Copied ✓"; };
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(text).then(done, function () { window.prompt("Copy the requests:", text); });
    } else {
      window.prompt("Copy the requests:", text);
    }
  }

  function runCreate(step) {
    var base = serverBase(), calls = step.capture.slice();
    if (base.indexOf("//" + REFERENCE_SERVER) !== -1) {
      var first = document.getElementById("wiz-result-0");
      first.className = "wiz-call-result err";
      first.textContent = "Not sent. Saving to the public reference service is switched off - use \"Copy the requests\", or set the server field to your own OpenRiC server.";
      return;
    }
    (function chain(i) {
      if (i >= calls.length) return;
      var call = calls[i], body = buildBody(call, i);
      var slot = document.getElementById("wiz-result-" + i);
      slot.className = "wiz-call-result pending"; slot.textContent = "…creating";
      fetch(base + call.path, {
        method: call.method,
        headers: { "Content-Type": "application/json", "Accept": "application/json" },
        body: body ? JSON.stringify(body) : null
      }).then(function (r) {
        return r.json().then(function (j) { return { ok: r.ok, status: r.status, j: j }; })
          .catch(function () { return { ok: r.ok, status: r.status, j: null }; });
      }).then(function (res) {
        if (res.ok && res.j && res.j.id != null) {
          if (call.save_as) state.captured[call.save_as] = res.j.id;
          slot.className = "wiz-call-result ok";
          slot.textContent = "✓ " + res.status + " — created id " + res.j.id + (res.j.href ? " (" + res.j.href + ")" : "");
          paintBodies(step);
          chain(i + 1);
        } else {
          slot.className = "wiz-call-result err";
          slot.textContent = res.status === 401
            ? "✗ 401 - this server needs an API key, and the wizard does not send one. Copy the request and run it with your key."
            : "✗ " + res.status + " — " + (res.j && (res.j.detail || res.j.title || res.j.message || JSON.stringify(res.j)) || "error");
        }
      }).catch(function (e) {
        slot.className = "wiz-call-result err";
        slot.textContent = "✗ network/CORS error — " + e.message;
      });
    })(0);
  }

  // ---- step rendering ---------------------------------------------------
  function renderStep() {
    var step = state.byId[state.current];
    var why = el("div", { class: "wiz-why", id: "wiz-why" });
    var holder = el("div", { id: "wiz-after-holder" });
    var choices = el("div", { class: "wiz-choices" });
    step.choices.forEach(function (c, i) {
      choices.appendChild(el("button", { class: "wiz-choice", onclick: function () { choose(step, i, choices, why, holder); } }, [
        el("span", { class: "wiz-choice-label", text: c.label }),
        c.entity && c.entity !== "—" ? el("span", { class: "wiz-choice-id", text: c.entity }) : null
      ]));
    });
    var note = step.note ? el("div", { class: "wiz-note", html: step.note }) : null;
    swap(el("div", { class: "wiz-panel" }, [progress(), el("h2", { class: "wiz-prompt", text: step.prompt }), note, choices, why, holder]));
  }

  function choose(step, i, choices, why, holder) {
    var c = step.choices[i];
    Array.prototype.forEach.call(choices.children, function (b) { b.classList.remove("sel-ok", "sel-no"); });
    choices.children[i].classList.add(c.correct ? "sel-ok" : "sel-no");
    why.className = "wiz-why show " + (c.correct ? "fit" : "nofit");
    why.innerHTML = "";
    why.appendChild(el("strong", { text: c.label + (c.entity && c.entity !== "—" ? " (" + c.entity + ")" : "") + ": " }));
    why.appendChild(document.createTextNode(c.why));
    holder.innerHTML = "";
    if (!c.correct) { delete state.decisions[step.id]; return; }
    state.decisions[step.id] = { label: c.label, entity: c.entity || null, next: c.next || null };

    // Route: choice.next → step.next → next-in-array → outcome.
    state.nextId = c.next || step.next || afterInArray(step.id) || null;
    if (step.capture && step.capture.length) holder.appendChild(captureBlock(step));
    holder.appendChild(el("div", { class: "wiz-run-row" }, [
      el("button", { class: "wiz-btn wiz-next", onclick: function () { goTo(state.nextId); } },
        [state.nextId ? "Next →" : "See the result →"])
    ]));
  }

  // ---- complete outcome: the traversed path, not unrelated branches -----
  function resultData() {
    var calls = [], nodes = [], edges = [], warnings = [], defined = {};
    var path = state.trail.filter(function (id) { return !!state.decisions[id]; });
    path.forEach(function (id) {
      var step = state.byId[id];
      (step.capture || []).forEach(function (call, i) {
        var body = bodyForStep(step, call, i);
        var op = {
          step: id, comment: call.comment || "", method: call.method,
          path: call.path, body: body
        };
        if (call.save_as) op.save_as = call.save_as;
        // Evaluate references BEFORE registering this operation's output.
        var refs = JSON.stringify(body || {}).match(/\{\{([A-Za-z0-9_]+)\.id\}\}/g) || [];
        refs.forEach(function (r) {
          var name = r.substring(2, r.length - 5);
          if (!defined[name]) warnings.push("Unresolved or forward reference " + r + " in " + id + " (" + call.path + ")");
        });
        if (call.save_as) {
          if (defined[call.save_as]) warnings.push("Duplicate save_as alias: " + call.save_as);
          defined[call.save_as] = true;
        }
        calls.push(op);
        if (call.path === "/relations") {
          edges.push({ step: id, relation_type: body && body.relation_type || "unspecified",
            subject_id: body && body.subject_id || null,
            object_id: body && body.object_id || null });
        } else if (call.save_as) {
          nodes.push({ id: call.save_as, type: call.path.replace(/^\//, ""),
            title: body && (body.title || body.name || body.label) || call.save_as,
            created_id: state.captured[call.save_as] != null ? state.captured[call.save_as] : null });
          // The record-part parent_id is an explicit relationship in the request body.
          if (body && body.parent_id) edges.push({ step: id, relation_type: "parent_id", subject_id: "{{" + call.save_as + ".id}}", object_id: body.parent_id });
        }
      });
    });
    return {
      format: "openric-wizard-result", version: 1,
      scenario: { id: state.scenario.id || "ai-suggestion", title: state.scenario.title || "",
        generated: state.scenario.generated === true,
        standard: "RiC-CM (verify applicable version)" },
      outcome: state.scenario.outcome || {},
      decisions: path.map(function (id) { return { step: id, choice: state.decisions[id].label, entity: state.decisions[id].entity }; }),
      entities: nodes, relationships: edges, operations: calls,
      warnings: Array.from(new Set(warnings))
    };
  }

  function requestText(operations) {
    return operations.map(function (o) {
      return (o.comment ? "// " + o.comment + "\n" : "") +
        o.method + " " + o.path + (o.body ? "\n" + JSON.stringify(o.body, null, 2) : "") +
        (o.save_as ? "\n// save_as: " + o.save_as : "");
    }).join("\n\n");
  }

  function copyAll(text, btn) {
    var copied = function () { btn.textContent = "Copied ✓"; };
    if (navigator.clipboard && navigator.clipboard.writeText)
      navigator.clipboard.writeText(text).then(copied, function () { window.prompt("Copy result:", text); });
    else window.prompt("Copy result:", text);
  }

  function downloadResult(text, filename) {
    var blob = new Blob([text], { type: "application/json;charset=utf-8" });
    var url = URL.createObjectURL(blob);
    var a = el("a", { href: url, download: filename });
    document.body.appendChild(a); a.click(); a.remove();
    setTimeout(function () { URL.revokeObjectURL(url); }, 3000);
  }

  function renderOutcome() {
    if (window.openricTrack && state.scenario) window.openricTrack("wizard_completed", state.scenario.id || "(unnamed)");
    var o = state.scenario.outcome || {}, result = resultData();
    var json = JSON.stringify(result, null, 2);
    var requests = requestText(result.operations);
    var links = el("div", { class: "wiz-out-links" });
    (o.links || []).forEach(function (l) { links.appendChild(el("a", { class: "wiz-out-link", href: l.href }, [l.label + " →"])); });
    var built = Object.keys(state.captured).length
      ? el("p", { class: "wiz-built", text: "Created live: " + Object.keys(state.captured).map(function (k) { return k + " #" + state.captured[k]; }).join(" · ") })
      : null;
    var summary = el("div", { class: "wiz-result-group" }, [
      el("h3", { text: "Full proposed model" }),
      el("p", { class: "wiz-hint", text: "Relationship graph/list, not an archival hierarchy. Only operations from the path you completed are included. Uncreated entities retain symbolic IDs." })
    ]);
    var entities = el("ul", { class: "wiz-result-list" });
    result.entities.forEach(function (n) {
      entities.appendChild(el("li", {}, [el("strong", { text: n.title }),
        el("span", { text: " — " + n.type + " (" + n.id + ")" + (n.created_id != null ? " · created #" + n.created_id : "") })]));
    });
    summary.appendChild(el("h4", { text: "Entities (" + result.entities.length + ")" }));
    summary.appendChild(result.entities.length ? entities : el("p", { text: "No entity creations on this path." }));
    var relationships = el("div", { class: "wiz-relationship-list" });
    var titles = {};
    result.entities.forEach(function (n) { titles[n.id] = n.title; });
    var pretty = function (v) {
      var m = typeof v === "string" && v.match(/^\{\{([A-Za-z0-9_]+)\.id\}\}$/);
      return m && titles[m[1]] ? titles[m[1]] + " (" + m[1] + ")" : String(v);
    };
    result.relationships.forEach(function (r) {
      relationships.appendChild(el("div", { class: "wiz-relationship" }, [
        el("span", { class: "wiz-rel-node", text: pretty(r.subject_id) }),
        el("span", { class: "wiz-rel-type", text: "— " + r.relation_type + " →" }),
        el("span", { class: "wiz-rel-node", text: pretty(r.object_id) })
      ]));
    });
    summary.appendChild(el("h4", { text: "Explicit relationships (" + result.relationships.length + ")" }));
    summary.appendChild(result.relationships.length ? relationships : el("p", { text: "No explicit relationship operations on this path." }));
    if (result.warnings.length) {
      var warningBox = el("div", { class: "wiz-result-warnings", role: "alert" }, [el("strong", { text: "Check before using this model:" })]);
      result.warnings.forEach(function (w) { warningBox.appendChild(el("p", { text: w })); });
      summary.appendChild(warningBox);
    }
    var buttons = el("div", { class: "wiz-run-row" }, [
      el("button", { class: "wiz-btn", onclick: function (e) { copyAll(requests, e.currentTarget); } }, ["Copy all API requests"]),
      el("button", { class: "wiz-btn", onclick: function (e) { copyAll(json, e.currentTarget); } }, ["Copy complete JSON"]),
      el("button", { class: "wiz-btn wiz-next", onclick: function () {
        downloadResult(json, "openric-" + String(state.scenario.id || "wizard").replace(/[^a-z0-9_-]/gi, "-") + "-result.json");
      } }, ["Download JSON ↓"])
    ]);
    var reqDetails = el("details", { class: "wiz-result-details" }, [
      el("summary", { text: "All API operations (" + result.operations.length + ")" }),
      el("pre", { class: "wiz-result-code", text: requests || "No operations for the selected path." })
    ]);
    var jsonDetails = el("details", { class: "wiz-result-details" }, [
      el("summary", { text: "Complete JSON result" }),
      el("pre", { class: "wiz-result-code", text: json })
    ]);
    swap(el("div", { class: "wiz-panel wiz-outcome" }, [
      el("div", { class: "wiz-verdict", text: o.verdict || "Done." }),
      o.summary ? el("p", { text: o.summary }) : null,
      built, summary, buttons, reqDetails, jsonDetails, links,
      el("button", { class: "wiz-btn", onclick: restart }, ["↺ Start over"])
    ]));
  }

  // A model-written scenario says so on every step and on the outcome, so it is never taken for a curated one (AHG-AIIA-004, 27 Nov 2026).
  function generatedNotice() {
    return el("div", { class: "wiz-generated", role: "note",
      text: "Suggested by an AI model from your description. It is not a curated scenario: check each choice against RiC-CM 1.0 before you rely on it." });
  }
  function swap(node) {
    var h = document.getElementById("wiz-stage"); h.innerHTML = "";
    if (state.scenario && state.scenario.generated === true) h.appendChild(generatedNotice());
    h.appendChild(node);
  }

  function restart() { state.captured = {}; state.trail = []; state.decisions = {}; state.edits = {}; goTo(state.scenario.steps[0].id); }
  function start() {
    if (window.openricTrack && state.scenario) window.openricTrack("wizard_started", state.scenario.id || "(unnamed)");
    swap(el("div", {}, [])); state.trail = []; state.decisions = {}; state.edits = {}; goTo(state.scenario.steps[0].id);
  }

  // Fetch JSON with an r.ok check (clear errors, not "Unexpected token <")
  // and a couple of retries — GitHub Pages briefly 404s every path while it
  // swaps in a new build, so a load during that window self-heals.
  function getJSON(url, tries) {
    tries = tries || 1;
    return fetch(url, { cache: "no-cache" }).then(function (r) {
      if (!r.ok) throw new Error("HTTP " + r.status);
      return r.json();
    }).catch(function (e) {
      if (tries > 1) return new Promise(function (res) { setTimeout(res, 900); }).then(function () { return getJSON(url, tries - 1); });
      throw e;
    });
  }

  // AI-assisted: "describe your material" → gateway-proxied suggestion → render
  // as a scenario through the same engine. Inert server returns 503 (handled).
  function aiPanel() {
    return el("div", { class: "wiz-ai" }, [
      el("div", { class: "wiz-ai-head", text: "…or describe your own material (AI-assisted)" }),
      el("textarea", { id: "wiz-ai-desc", class: "wiz-ai-input", rows: "2",
        placeholder: "e.g. a parish baptism register, 1881–1899, with hundreds of entries" }),
      el("div", { class: "wiz-ai-row" }, [
        el("button", { class: "wiz-btn", id: "wiz-ai-go", onclick: suggest }, ["Suggest a model ▶"]),
        el("span", { id: "wiz-ai-msg", class: "wiz-ai-msg" })
      ])
    ]);
  }

  function suggest(retried) {
    var desc = ((document.getElementById("wiz-ai-desc") || {}).value || "").trim();
    var msg = document.getElementById("wiz-ai-msg");
    var btn = document.getElementById("wiz-ai-go");
    if (desc.length < 8) { msg.textContent = "Describe it in a sentence or two."; return; }
    btn.disabled = true;
    // Live progress hint — the gateway model takes ~30s, so count up so the
    // user knows it's working rather than hung.
    var started = Date.now();
    msg.className = "wiz-ai-msg working";
    var tick = function () {
      var s = Math.round((Date.now() - started) / 1000);
      msg.textContent = (retried === true ? "The model was idle and is loading; trying again… " : "Generating a model… ") + s + "s · this usually takes ~30s";
    };
    tick();
    var timer = setInterval(tick, 1000);
    var stop = function () { clearInterval(timer); btn.disabled = false; msg.className = "wiz-ai-msg"; };
    fetch(serverBase() + "/wizard/suggest", {
      method: "POST",
      headers: { "Content-Type": "application/json", "Accept": "application/json" },
      body: JSON.stringify({ description: desc })
    }).then(function (r) {
      return r.json().then(function (j) { return { ok: r.ok, status: r.status, j: j }; })
        .catch(function () { return { ok: r.ok, status: r.status, j: null }; });
    }).then(function (res) {
      stop();
      if (res.ok && res.j && Array.isArray(res.j.steps)) {
        state.scenario = res.j;
        state.byId = {};
        res.j.steps.forEach(function (s) { state.byId[s.id] = s; });
        state.captured = {}; state.trail = []; state.decisions = {}; state.edits = {};
        msg.textContent = "";
        start();
      } else if (res.status === 503 && res.j && res.j.error === "model_warming" && retried !== true) {
        // The first call woke the model; one automatic retry usually succeeds.
        suggest(true);
      } else {
        msg.textContent = (res.j && res.j.message) || ("Couldn't generate a model (" + res.status + ").");
      }
    }).catch(function (e) { stop(); msg.textContent = "Network error - " + e.message; });
  }

  function boot() {
    root = document.getElementById("wizard");
    if (!root) return;
    var id = (new URLSearchParams(location.search)).get("scenario") || root.getAttribute("data-scenario") || "magnetic-tape";
    getJSON("/assets/data/scenarios/index.json", 2).catch(function () { return []; })
      .then(function (idx) {
        state.index = idx || [];
        return getJSON("/assets/data/scenarios/" + id + ".json", 4);
      })
      .then(function (data) {
        state.scenario = data;
        state.byId = {};
        data.steps.forEach(function (s) { state.byId[s.id] = s; });
        root.querySelector("#wiz-title").textContent = data.title;
        root.querySelector("#wiz-intro").textContent = data.intro;
        root.querySelector("#wiz-intro-q").textContent = data.question;
        var sh = root.querySelector("#wiz-settings-holder");
        var pick = scenarioPicker(); if (pick) sh.appendChild(pick);
        sh.appendChild(settingsPanel());
        sh.appendChild(aiPanel());
        root.querySelector("#wiz-start").addEventListener("click", start);
      })
      .catch(function (e) { root.querySelector("#wiz-stage").textContent = "Could not load scenario \"" + id + "\" (" + e.message + "). Try a hard refresh — Ctrl/Cmd+Shift+R."; });
  }

  if (document.readyState !== "loading") boot(); else document.addEventListener("DOMContentLoaded", boot);
})();
