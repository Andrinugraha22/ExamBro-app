// OMML (<m:oMath> / <m:oMathPara>) -> LaTeX converter & plain math text fallback
const SYM = {
  "×": "\\times ", "÷": "\\div ", "±": "\\pm ", "∓": "\\mp ",
  "≤": "\\le ", "≥": "\\ge ", "≠": "\\ne ", "≈": "\\approx ", "≡": "\\equiv ", "≅": "\\cong ", "∼": "\\sim ", "∝": "\\propto ",
  "∞": "\\infty ", "∂": "\\partial ", "∇": "\\nabla ", "∀": "\\forall ", "∃": "\\exists ", "∄": "\\nexists ",
  "∈": "\\in ", "∉": "\\notin ", "∋": "\\ni ", "⊂": "\\subset ", "⊄": "\\not\\subset ", "⊆": "\\subseteq ", "⊃": "\\supset ", "⊇": "\\supseteq ",
  "∪": "\\cup ", "∩": "\\cap ", "∅": "\\emptyset ", "∧": "\\land ", "∨": "\\lor ", "¬": "\\neg ",
  "⇒": "\\Rightarrow ", "⇐": "\\Leftarrow ", "⇔": "\\Leftrightarrow ", "→": "\\to ", "←": "\\leftarrow ", "↔": "\\leftrightarrow ", "↦": "\\mapsto ",
  "⋅": "\\cdot ", "·": "\\cdot ", "•": "\\bullet ", "∘": "\\circ ", "°": "^\\circ ",
  "′": "'", "″": "''", "‴": "'''", "…": "\\ldots ", "⋯": "\\cdots ", "⋮": "\\vdots ", "⋱": "\\ddots ",
  "⊥": "\\perp ", "∥": "\\parallel ", "∠": "\\angle ", "△": "\\triangle ", "□": "\\square ",
  "ℓ": "\\ell ", "ℏ": "\\hbar ", "ℜ": "\\Re ", "ℑ": "\\Im ", "℘": "\\wp ", "ℵ": "\\aleph ",
  "ℝ": "\\mathbb{R}", "ℤ": "\\mathbb{Z}", "ℕ": "\\mathbb{N}", "ℚ": "\\mathbb{Q}", "ℂ": "\\mathbb{C}",
  "−": "-", "–": "-", "—": "-", "∗": "*",
  "α": "\\alpha ", "β": "\\beta ", "γ": "\\gamma ", "δ": "\\delta ", "ε": "\\varepsilon ", "ϵ": "\\epsilon ",
  "ζ": "\\zeta ", "η": "\\eta ", "θ": "\\theta ", "ϑ": "\\vartheta ", "ι": "\\iota ", "κ": "\\kappa ",
  "λ": "\\lambda ", "μ": "\\mu ", "ν": "\\nu ", "ξ": "\\xi ", "π": "\\pi ", "ϖ": "\\varpi ",
  "ρ": "\\rho ", "ϱ": "\\varrho ", "σ": "\\sigma ", "ς": "\\varsigma ", "τ": "\\tau ", "υ": "\\upsilon ",
  "φ": "\\varphi ", "ϕ": "\\phi ", "χ": "\\chi ", "ψ": "\\psi ", "ω": "\\omega ",
  "Γ": "\\Gamma ", "Δ": "\\Delta ", "Θ": "\\Theta ", "Λ": "\\Lambda ", "Ξ": "\\Xi ",
  "Π": "\\Pi ", "Σ": "\\Sigma ", "Υ": "\\Upsilon ", "Φ": "\\Phi ", "Ψ": "\\Psi ", "Ω": "\\Omega "
};

const NARY = {
  "∑": "\\sum", "∏": "\\prod", "∐": "\\coprod",
  "∫": "\\int", "∬": "\\iint", "∭": "\\iiint", "∮": "\\oint", "∯": "\\oiint",
  "⋃": "\\bigcup", "⋂": "\\bigcap", "⋁": "\\bigvee", "⋀": "\\bigwedge",
  "⨁": "\\bigoplus", "⨂": "\\bigotimes"
};

const FUNCS = new Set([
  "sin", "cos", "tan", "csc", "sec", "cot",
  "arcsin", "arccos", "arctan", "sinh", "cosh", "tanh", "coth",
  "log", "ln", "lg", "exp", "lim", "limsup", "liminf",
  "max", "min", "sup", "inf", "det", "gcd", "arg", "deg", "dim", "ker", "Pr"
]);

const DELIM_L = {
  "": ".", "(": "(", "[": "[", "{": "\\{", "|": "|", "‖": "\\|",
  "⟨": "\\langle", "〈": "\\langle", "⌊": "\\lfloor", "⌈": "\\lceil"
};
const DELIM_R = {
  "": ".", ")": ")", "]": "]", "}": "\\}", "|": "|", "‖": "\\|",
  "⟩": "\\rangle", "〉": "\\rangle", "⌋": "\\rfloor", "⌉": "\\rceil"
};

const child = (node, name) => (node && node.c || []).find(x => x.n === name);
const children = (node, name) => (node && node.c || []).filter(x => x.n === name);
const val = (node, name) => {
  const ch = child(node, name);
  return ch && ch.a ? ch.a["m:val"] : undefined;
};

function escText(s) {
  return String(s).replace(/([\\{}$&#_%^])/g, "\\$1");
}

function mapMathChars(s) {
  let out = "";
  for (const ch of String(s)) {
    if (SYM[ch]) out += SYM[ch];
    else if (ch === "{" || ch === "}" || ch === "%" || ch === "#" || ch === "&" || ch === "\\") out += "\\" + ch;
    else out += ch;
  }
  return out;
}

function plainTextOf(node) {
  if (!node) return "";
  if (node.n === "#text") return node.t || "";
  return (node.c || []).map(plainTextOf).join("");
}

function renderRun(node) {
  const rPr = child(node, "m:rPr");
  const isNor = !!(rPr && child(rPr, "m:nor")) && val(rPr, "m:nor") !== "0";
  const sty = rPr ? val(rPr, "m:sty") : undefined;
  const scr = rPr ? val(rPr, "m:scr") : undefined;
  const raw = children(node, "m:t").concat(children(node, "w:t")).map(plainTextOf).join("");
  if (!raw) return "";

  if (isNor) return `\\text{${escText(raw)}}`;
  const trim = raw.trim();
  if (FUNCS.has(trim)) return `\\${trim} `;

  if (scr === "double-struck") return `\\mathbb{${mapMathChars(raw)}}`;
  if (scr === "script") return `\\mathcal{${mapMathChars(raw)}}`;
  if (scr === "fraktur") return `\\mathfrak{${mapMathChars(raw)}}`;

  if (sty === "p" && /^[A-Za-z][A-Za-z0-9\s/.-]*$/.test(raw)) {
    return raw.includes(" ") ? `\\text{${escText(raw)}}` : `\\mathrm{${raw}}`;
  }
  if (sty === "b" && /^[A-Za-z0-9]+$/.test(raw)) return `\\mathbf{${raw}}`;
  return mapMathChars(raw);
}

function renderNodes(list) {
  return (list || []).map(renderNode).join("");
}

function renderEl(node, name) {
  const ch = child(node, name);
  return ch ? renderNodes(ch.c) : "";
}

function stripOuterParens(s) {
  const t = s.trim();
  if (t.startsWith("\\left(") && t.endsWith("\\right)")) {
    return t.slice(6, -7).trim();
  }
  return t;
}

export function renderNode(node) {
  if (!node) return "";
  if (node.n === "#text") return node.t ? mapMathChars(node.t) : "";

  switch (node.n) {
    case "m:oMathPara":
      return children(node, "m:oMath").map(renderNode).filter(Boolean).join(" ");
    case "m:oMath":
      return renderNodes(node.c).trim();
    case "m:r":
      return renderRun(node);
    case "m:e":
    case "m:num":
    case "m:den":
    case "m:sub":
    case "m:sup":
    case "m:deg":
    case "m:lim":
    case "m:fName":
    case "m:box":
      return renderNodes(node.c);
    case "m:borderBox":
      return `\\boxed{${renderEl(node, "m:e")}}`;
    case "m:phant":
      return `\\phantom{${renderEl(node, "m:e")}}`;
    case "m:f": {
      const fPr = child(node, "m:fPr");
      const type = fPr ? val(fPr, "m:type") : "bar";
      const num = renderEl(node, "m:num").trim();
      const den = renderEl(node, "m:den").trim();
      if (type === "noBar") return `\\binom{${num}}{${den}}`;
      if (type === "lin") return `{${num}}/{${den}}`;
      return `\\frac{${num}}{${den}}`;
    }
    case "m:rad": {
      const radPr = child(node, "m:radPr");
      const degHide = radPr && child(radPr, "m:degHide") && val(radPr, "m:degHide") !== "0";
      const deg = degHide ? "" : renderEl(node, "m:deg").trim();
      const body = renderEl(node, "m:e").trim();
      return deg ? `\\sqrt[${deg}]{${body}}` : `\\sqrt{${body}}`;
    }
    case "m:sSup": {
      const e = renderEl(node, "m:e").trim();
      const sup = renderEl(node, "m:sup").trim();
      return `{${e}}^{${sup}}`;
    }
    case "m:sSub": {
      const e = renderEl(node, "m:e").trim();
      const sub = renderEl(node, "m:sub").trim();
      return `{${e}}_{${sub}}`;
    }
    case "m:sSubSup": {
      const e = renderEl(node, "m:e").trim();
      const sub = renderEl(node, "m:sub").trim();
      const sup = renderEl(node, "m:sup").trim();
      return `{${e}}_{${sub}}^{${sup}}`;
    }
    case "m:sPre": {
      const e = renderEl(node, "m:e").trim();
      const sub = renderEl(node, "m:sub").trim();
      const sup = renderEl(node, "m:sup").trim();
      return `{}_{${sub}}^{${sup}}{${e}}`;
    }
    case "m:nary": {
      const pr = child(node, "m:naryPr");
      const chr = (pr ? val(pr, "m:chr") : undefined) ?? "∫";
      const op = NARY[chr] || mapMathChars(chr) || "\\int";
      const subHide = pr && child(pr, "m:subHide") && val(pr, "m:subHide") !== "0";
      const supHide = pr && child(pr, "m:supHide") && val(pr, "m:supHide") !== "0";
      const sub = subHide ? "" : renderEl(node, "m:sub").trim();
      const sup = supHide ? "" : renderEl(node, "m:sup").trim();
      const body = renderEl(node, "m:e").trim();
      return `${op}${sub ? `_{${sub}}` : ""}${sup ? `^{${sup}}` : ""} ${body}`;
    }
    case "m:d": {
      const pr = child(node, "m:dPr");
      const beg = pr && child(pr, "m:begChr") ? (val(pr, "m:begChr") ?? "") : "(";
      const end = pr && child(pr, "m:endChr") ? (val(pr, "m:endChr") ?? "") : ")";
      const sep = pr && child(pr, "m:sepChr") ? (val(pr, "m:sepChr") ?? "") : "|";
      const es = children(node, "m:e");

      // Piecewise cases: \left\{ \begin{eqArr} \right.
      if (beg === "{" && end === "" && es.length === 1 && child(es[0], "m:eqArr")) {
        const eq = child(es[0], "m:eqArr");
        const rows = children(eq, "m:e").map(x => renderNodes(x.c).trim());
        return `\\begin{cases} ${rows.join(" \\\\ ")} \\end{cases}`;
      }
      // Matrix with delimiters: \left( \begin{matrix} \right)
      if (es.length === 1 && child(es[0], "m:m")) {
        const mTex = renderNode(child(es[0], "m:m"));
        const inner = mTex.replace(/^\\begin\{matrix\}/, "").replace(/\\end\{matrix\}$/, "");
        if (beg === "(" && end === ")") return `\\begin{pmatrix}${inner}\\end{pmatrix}`;
        if (beg === "[" && end === "]") return `\\begin{bmatrix}${inner}\\end{bmatrix}`;
        if (beg === "{" && end === "}") return `\\begin{Bmatrix}${inner}\\end{Bmatrix}`;
        if (beg === "|" && end === "|") return `\\begin{vmatrix}${inner}\\end{vmatrix}`;
        if (beg === "‖" && end === "‖") return `\\begin{Vmatrix}${inner}\\end{Vmatrix}`;
      }

      const l = DELIM_L[beg] ?? mapMathChars(beg);
      const r = DELIM_R[end] ?? mapMathChars(end);
      const s = sep === "|" ? " \\mid " : sep === "," ? ", " : mapMathChars(sep);
      const inner = es.map(x => renderNodes(x.c).trim()).join(s);
      return `\\left${l} ${inner} \\right${r}`;
    }
    case "m:func": {
      const fn = renderEl(node, "m:fName").trim();
      const body = renderEl(node, "m:e").trim();
      const cleanFn = FUNCS.has(fn) ? `\\${fn}` : fn;
      return `${cleanFn} ${body}`;
    }
    case "m:limLow": {
      const e = renderEl(node, "m:e").trim();
      const lim = renderEl(node, "m:lim").trim();
      const plain = e.replace(/^\\/, "").trim();
      if (FUNCS.has(plain)) return `\\${plain}_{${lim}}`;
      return `\\underset{${lim}}{${e}}`;
    }
    case "m:limUpp": {
      const e = renderEl(node, "m:e").trim();
      const lim = renderEl(node, "m:lim").trim();
      return `\\overset{${lim}}{${e}}`;
    }
    case "m:acc": {
      const pr = child(node, "m:accPr");
      const chr = (pr ? val(pr, "m:chr") : undefined) ?? "\u0302";
      const body = renderEl(node, "m:e").trim();
      const multi = body.replace(/\\[a-zA-Z]+/g, "x").replace(/[{}]/g, "").length > 1;
      if (chr === "\u20D7" || chr === "→") return multi ? `\\overrightarrow{${body}}` : `\\vec{${body}}`;
      if (chr === "\u20D6" || chr === "←") return `\\overleftarrow{${body}}`;
      if (chr === "\u20E1" || chr === "↔") return `\\overleftrightarrow{${body}}`;
      if (chr === "\u0304" || chr === "\u0305" || chr === "¯") return multi ? `\\overline{${body}}` : `\\bar{${body}}`;
      if (chr === "\u0303" || chr === "~") return multi ? `\\widetilde{${body}}` : `\\tilde{${body}}`;
      if (chr === "\u0307") return `\\dot{${body}}`;
      if (chr === "\u0308") return `\\ddot{${body}}`;
      if (chr === "\u0306") return `\\breve{${body}}`;
      if (chr === "\u030C") return `\\check{${body}}`;
      return multi ? `\\widehat{${body}}` : `\\hat{${body}}`;
    }
    case "m:bar": {
      const pr = child(node, "m:barPr");
      const pos = pr ? val(pr, "m:pos") : "top";
      const body = renderEl(node, "m:e").trim();
      return pos === "bot" ? `\\underline{${body}}` : `\\overline{${body}}`;
    }
    case "m:groupChr": {
      const pr = child(node, "m:groupChrPr");
      const chr = pr ? val(pr, "m:chr") : undefined;
      const pos = pr ? val(pr, "m:pos") : "bot";
      const body = renderEl(node, "m:e").trim();
      if (chr === "⏞") return `\\overbrace{${body}}`;
      if (chr === "⏟") return `\\underbrace{${body}}`;
      if (chr === "→") return pos === "bot" ? `\\underrightarrow{${body}}` : `\\overrightarrow{${body}}`;
      if (chr === "←") return pos === "bot" ? `\\underleftarrow{${body}}` : `\\overleftarrow{${body}}`;
      return pos === "top" ? `\\overbrace{${body}}` : `\\underbrace{${body}}`;
    }
    case "m:m": {
      const rows = children(node, "m:mr").map(mr =>
        children(mr, "m:e").map(e => renderNodes(e.c).trim()).join(" & ")
      );
      return `\\begin{matrix} ${rows.join(" \\\\ ")} \\end{matrix}`;
    }
    case "m:eqArr": {
      const rows = children(node, "m:e").map(e => renderNodes(e.c).trim());
      return `\\begin{aligned} ${rows.join(" \\\\ ")} \\end{aligned}`;
    }
    default:
      if (node.n && node.n.endsWith("Pr")) return "";
      return node.c ? renderNodes(node.c) : "";
  }
}

export function ommlToTex(node) {
  if (!node) return "";
  const isPara = node.n === "m:oMathPara";
  const tex = renderNode(node).replace(/\s+/g, " ").trim();
  if (!tex) return "";
  return isPara ? `$$${tex}$$` : `$${tex}$`;
}

// Convert LaTeX string to readable Unicode plain text (for Word/Excel export)
const SUP_MAP = { "0": "⁰", "1": "¹", "2": "²", "3": "³", "4": "⁴", "5": "⁵", "6": "⁶", "7": "⁷", "8": "⁸", "9": "⁹", "+": "⁺", "-": "⁻", "=": "⁼", "(": "⁽", ")": "⁾", "n": "ⁿ", "i": "ⁱ" };
const SUB_MAP = { "0": "₀", "1": "₁", "2": "₂", "3": "₃", "4": "₄", "5": "₅", "6": "₆", "7": "₇", "8": "₈", "9": "₉", "+": "₊", "-": "₋", "=": "₌", "(": "₍", ")": "₎", "a": "ₐ", "e": "ₑ", "o": "ₒ", "x": "ₓ", "n": "ₙ", "i": "ᵢ" };
const toSup = s => [...s].every(c => SUP_MAP[c]) ? [...s].map(c => SUP_MAP[c]).join("") : `^(${s})`;
const toSub = s => [...s].every(c => SUB_MAP[c]) ? [...s].map(c => SUB_MAP[c]).join("") : `_${s}`;

const TEX_REPL = [
  [/\^\\circ\b|\\circ\b/g, "°"],
  [/\^\{([^{}]+)\}/g, (_, a) => toSup(a.trim())],
  [/_\{([^{}]+)\}/g, (_, a) => toSub(a.trim())],
  [/\\sqrt\[([^\]]+)\]\{([^{}]+)\}/g, "$1√($2)"],
  [/\\sqrt\{([^{}]+)\}/g, "√($1)"],
  [/\\frac\{([^{}]+)\}\{([^{}]+)\}/g, (m, a, b) => {
    const sa = /^[A-Za-z0-9α-ωΑ-Ω⁰¹²³⁴⁵⁶⁷⁸⁹₀₁₂₃₄₅₆₇₈₉]+$/.test(a.trim()) ? a.trim() : `(${a.trim()})`;
    const sb = /^[A-Za-z0-9α-ωΑ-Ω⁰¹²³⁴⁵⁶⁷⁸⁹₀₁₂₃₄₅₆₇₈₉]+$/.test(b.trim()) ? b.trim() : `(${b.trim()})`;
    return `${sa}/${sb}`;
  }],
  [/\\binom\{([^{}]+)\}\{([^{}]+)\}/g, "C($1,$2)"],
  [/\\(?:overrightarrow|vec|overline|bar|hat|widehat|tilde|widetilde|underline|boxed)\{([^{}]+)\}/g, "$1"],
  [/\\(?:overset|underset)\{([^{}]+)\}\{([^{}]+)\}/g, "$2($1)"],
  [/\\(?:text|mathrm|mathbf|mathbb|mathcal|mathfrak)\{([^{}]+)\}/g, "$1"],
  [/\\begin\{(?:[pbvBV]?matrix|aligned)\}/g, "["],
  [/\\end\{(?:[pbvBV]?matrix|aligned)\}/g, "]"],
  [/\\begin\{cases\}/g, "{"],
  [/\\end\{cases\}/g, "}"],
  [/\\\\/g, "; "],
  [/\\times\b/g, "×"], [/\\div\b/g, "÷"], [/\\cdot\b/g, "·"], [/\\pm\b/g, "±"], [/\\mp\b/g, "∓"],
  [/\\le\b/g, "≤"], [/\\ge\b/g, "≥"], [/\\ne\b/g, "≠"], [/\\approx\b/g, "≈"], [/\\equiv\b/g, "≡"], [/\\cong\b/g, "≅"], [/\\sim\b/g, "∼"],
  [/\\infty\b/g, "∞"], [/\\partial\b/g, "∂"], [/\\nabla\b/g, "∇"],
  [/\\sum\b/g, "∑"], [/\\prod\b/g, "∏"], [/\\int\b/g, "∫"], [/\\iint\b/g, "∬"], [/\\iiint\b/g, "∭"], [/\\oint\b/g, "∮"],
  [/\\bigcup\b/g, "⋃"], [/\\bigcap\b/g, "⋂"],
  [/\\in\b/g, "∈"], [/\\notin\b/g, "∉"], [/\\subset\b/g, "⊂"], [/\\subseteq\b/g, "⊆"],
  [/\\cup\b/g, "∪"], [/\\cap\b/g, "∩"], [/\\emptyset\b/g, "∅"],
  [/\\forall\b/g, "∀"], [/\\exists\b/g, "∃"], [/\\land\b/g, "∧"], [/\\lor\b/g, "∨"], [/\\neg\b/g, "¬"],
  [/\\Rightarrow\b/g, "⇒"], [/\\Leftarrow\b/g, "⇐"], [/\\Leftrightarrow\b/g, "⇔"],
  [/\\to\b|\\rightarrow\b/g, "→"], [/\\leftarrow\b/g, "←"], [/\\leftrightarrow\b/g, "↔"],
  [/\\perp\b/g, "⊥"], [/\\parallel\b/g, "∥"], [/\\angle\b/g, "∠"], [/\\triangle\b/g, "△"],
  [/\\alpha\b/g, "α"], [/\\beta\b/g, "β"], [/\\gamma\b/g, "γ"], [/\\delta\b/g, "δ"],
  [/\\varepsilon\b|\\epsilon\b/g, "ε"], [/\\theta\b/g, "θ"], [/\\lambda\b/g, "λ"],
  [/\\mu\b/g, "μ"], [/\\pi\b/g, "π"], [/\\rho\b/g, "ρ"], [/\\sigma\b/g, "σ"],
  [/\\tau\b/g, "τ"], [/\\phi\b|\\varphi\b/g, "φ"], [/\\omega\b/g, "ω"],
  [/\\Delta\b/g, "Δ"], [/\\Sigma\b/g, "Σ"], [/\\Omega\b/g, "Ω"], [/\\Phi\b/g, "Φ"],
  [/\\ldots\b|\\cdots\b/g, "…"], [/\\mid\b/g, "|"],
  [/\\(?:left|right)([()\[\]|.])/g, "$1"],
  [/\\(?:left|right)\\([{}])/g, "$1"],
  [/\\(?:left|right)?\\langle\b/g, "⟨"], [/\\(?:left|right)?\\rangle\b/g, "⟩"],
  [/\\(sin|cos|tan|csc|sec|cot|arcsin|arccos|arctan|sinh|cosh|tanh|log|ln|lg|lim|max|min|sup|inf|det|gcd|exp)(?=[_\s(]|$)/g, "$1"]
];

export function texToPlain(str) {
  return String(str || "").replace(/\$\$([\s\S]+?)\$\$|\$([^\n$]+?)\$/g, (_, b, i) => {
    let t = (b || i || "").trim();
    for (let k = 0; k < 4; k++) {
      for (const [re, rep] of TEX_REPL) t = t.replace(re, rep);
      t = t.replace(/(?<![a-zA-Z])\{([^{}]+)\}/g, "$1");
    }
    return t.replace(/[{}]/g, "").replace(/\s+/g, " ").trim();
  });
}
