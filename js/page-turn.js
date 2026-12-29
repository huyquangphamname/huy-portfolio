/* Editorial Page-Turn Veil inspired by mailawork.com (zero-dependency, reduced-motion safe) */
(function () {
  var LABELS = {
    "book_portfolio.html": ["Cover", " & CV Pack"],
    "project_book.html": ["Project", " Book"],
    "index.html": ["Classic", " Index"],
    "flagship_data_products_2026.html": ["Flagship", " 2026"],
    "ielts_eos_case.html": ["IELTS", " EOS"],
    "living_wiki_okf_case.html": ["Living Wiki", " OKF"],
    "nexus_bank_ba_case.html": ["Nexus", " Bank"],
    "geng_ats_ba_case.html": ["GenG", " ATS"],
    "grab_reconciliation_case.html": ["Order", " Reconciliation"],
    "financial_dashboard_case.html": ["Automated", " P&L"],
    "seedcom_case.html": ["Seedcom", " Store Ops"],
    "manufacturing_case.html": ["Nam Thuan", " BPMN"],
    "ecommerce_strategy_case.html": ["Ecommerce", " Strategy"],
    "product_analytics_case.html": ["Product", " Analytics"]
  };

  var prefersReduced = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (prefersReduced) return;

  var style = document.createElement("style");
  style.textContent = [
    ".pt-veil{position:fixed;inset:0;z-index:99999;background:rgba(255,255,255,0.98);",
    "display:flex;align-items:center;justify-content:center;pointer-events:none;opacity:0;",
    "transition:opacity 240ms cubic-bezier(.22,1,.36,1);}",
    ".pt-veil.show{opacity:1;pointer-events:auto;}",
    ".pt-label{font-family:'Plus Jakarta Sans',-apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif;",
    "font-size:clamp(32px,6vw,64px);font-weight:800;letter-spacing:-0.04em;color:#081034;",
    "transform:translateY(10px) scale(.98);transition:transform 280ms cubic-bezier(.22,1,.36,1);}",
    ".pt-veil.show .pt-label{transform:translateY(0) scale(1);}",
    ".pt-label em{font-family:'Cormorant Garamond',Georgia,serif;font-style:italic;font-weight:600;color:#1644FF;font-size:1.12em;}",
    ".pt-dot{display:inline-block;width:.18em;height:.18em;background:#F24B05;margin-left:4px;vertical-align:baseline;}"
  ].join("");
  document.head.appendChild(style);

  function ensureVeil() {
    var existing = document.getElementById("ptVeil");
    if (existing) return existing;
    var el = document.createElement("div");
    el.id = "ptVeil";
    el.className = "pt-veil";
    el.setAttribute("aria-hidden", "true");
    el.innerHTML = '<div class="pt-label" id="ptLabel"></div>';
    document.body.appendChild(el);
    return el;
  }

  function showVeil(parts) {
    if (!document.body) return;
    var veil = ensureVeil();
    var lbl = document.getElementById("ptLabel");
    lbl.innerHTML = parts[0] + "<em>" + parts[1] + "</em><span class='pt-dot'></span>";
    requestAnimationFrame(function () {
      veil.classList.add("show");
    });
  }

  // Reveal cleanly when coming back via browser bfcache
  window.addEventListener("pageshow", function () {
    var veil = document.getElementById("ptVeil");
    if (veil) veil.classList.remove("show");
  });

  document.addEventListener("click", function (e) {
    if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
    var a = e.target.closest && e.target.closest("a[href]");
    if (!a) return;
    if (a.target === "_blank" || a.hasAttribute("download")) return;
    var raw = a.getAttribute("href") || "";
    if (!raw || raw.startsWith("#") || raw.startsWith("mailto:") || raw.startsWith("tel:") || raw.startsWith("http://") || raw.startsWith("https://")) return;
    var cleanFile = raw.split("#")[0].split("?")[0].split("/").pop();
    if (!cleanFile || !cleanFile.endsWith(".html")) return;
    if (cleanFile.endsWith(".pdf")) return;

    var curFile = window.location.pathname.split("/").pop() || "index.html";
    if (cleanFile === curFile) return;

    e.preventDefault();
    var parts = LABELS[cleanFile] || ["Turning", " Page"];
    if (raw.includes("#home")) parts = ["Book", " Cover"];
    showVeil(parts);
    setTimeout(function () {
      window.location.href = raw;
    }, 230);
  });
})();
