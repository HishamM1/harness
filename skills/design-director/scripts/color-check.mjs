#!/usr/bin/env node
import { readFileSync } from "node:fs";

const toLinear = (c) => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
const clamp = (x) => Math.min(1, Math.max(0, x));

function oklabToLinear([L, a, b]) {
	const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3;
	const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3;
	const s = (L - 0.0894841775 * a - 1.291485548 * b) ** 3;
	return [
		4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
		-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
		-0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
	].map(clamp);
}

function linearToOklab([r, g, b]) {
	const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
	const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
	const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
	return [
		0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
		1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
		0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s,
	];
}

function parseColor(raw) {
	const v = raw.trim().toLowerCase();
	let m = v.match(/^#([0-9a-f]{3}|[0-9a-f]{6})$/);
	if (m) {
		const h = m[1].length === 3 ? [...m[1]].map((c) => c + c).join("") : m[1];
		return { rgb: [0, 2, 4].map((i) => toLinear(parseInt(h.slice(i, i + 2), 16) / 255)), alpha: 1 };
	}
	m = v.match(/^rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:\s*[,/]\s*([\d.]+%?))?\s*\)$/);
	if (m) return { rgb: m.slice(1, 4).map((c) => toLinear(Number(c) / 255)), alpha: parseAlpha(m[4]) };
	m = v.match(/^oklch\(\s*([\d.]+%?)\s+([\d.]+)\s+([\d.]+)(?:\s*\/\s*([\d.]+%?))?\s*\)$/);
	if (m) {
		const L = m[1].endsWith("%") ? Number.parseFloat(m[1]) / 100 : Number(m[1]);
		const C = Number(m[2]);
		const h = (Number(m[3]) * Math.PI) / 180;
		return { rgb: oklabToLinear([L, C * Math.cos(h), C * Math.sin(h)]), alpha: parseAlpha(m[4]) };
	}
	return null;
}

function parseAlpha(a) {
	if (a === undefined) return 1;
	return a.endsWith("%") ? Number.parseFloat(a) / 100 : Number(a);
}

const luminance = ([r, g, b]) => 0.2126 * r + 0.7152 * g + 0.0722 * b;
function contrast(fg, bg) {
	const [hi, lo] = [luminance(fg), luminance(bg)].sort((x, y) => y - x);
	return (hi + 0.05) / (lo + 0.05);
}

const CVD = {
	protan: [
		[0.152286, 1.052583, -0.204868],
		[0.114503, 0.786281, 0.099216],
		[-0.003882, -0.048116, 1.051998],
	],
	deutan: [
		[0.367322, 0.860646, -0.227968],
		[0.280085, 0.672501, 0.047413],
		[-0.01182, 0.04294, 0.968881],
	],
	tritan: [
		[1.255528, -0.076749, -0.178779],
		[-0.078411, 0.930809, 0.147602],
		[0.004733, 0.691367, 0.3039],
	],
};
const simulate = (rgb, mat) => mat.map((row) => clamp(row[0] * rgb[0] + row[1] * rgb[1] + row[2] * rgb[2]));
const deltaE = (x, y) => Math.hypot(...linearToOklab(x).map((v, i) => v - linearToOklab(y)[i]));

function parseThemes(css) {
	const themes = {};
	const blockRe = /(@variant\s+(\w+)|:root|\.dark|\[data-theme="?(\w+)"?\])\s*\{([^{}]*)\}/g;
	for (const m of css.matchAll(blockRe)) {
		const name = m[2] ?? m[3] ?? (m[1] === ".dark" ? "dark" : "light");
		const vars = (themes[name] ??= {});
		for (const d of m[4].matchAll(/--([\w-]+)\s*:\s*([^;]+);/g)) vars[d[1]] = d[2].trim();
	}
	return themes;
}

function resolve(vars, name, depth = 0) {
	const v = vars[name];
	if (!v || depth > 10) return null;
	const ref = v.match(/^var\(--([\w-]+)\)$/);
	return ref ? resolve(vars, ref[1], depth + 1) : parseColor(v);
}

function pairsFor(names) {
	const has = (n) => names.includes(n);
	const pairs = [];
	const add = (fg, bg) => has(fg) && has(bg) && pairs.push([fg, bg]);
	const backgrounds = names.filter((n) => /^(color-)?(bg|surface(-sunken|-raised)?)$/.test(n));
	const isSupport = (n) => /-(tint|on|fg|glow|border|bg|on-\w+)$/.test(n);
	for (const fg of names.filter((n) => /(^|-)text-\d$/.test(n) || (/^color-(status|ai|accent|brand)(-|$)/.test(n) && !isSupport(n))))
		for (const bg of backgrounds) add(fg, bg);
	for (const n of names) {
		let m = n.match(/^(.*)-on$/) ?? n.match(/^(.*)-fg$/);
		if (m) add(n, has(m[1]) ? m[1] : `${m[1]}-bg`);
		m = n.match(/^(.*)-on-dark$/);
		if (m) add(n, has("color-surface-inverse") ? "color-surface-inverse" : "color-bg");
		m = n.match(/^color-on-(.*)$/);
		if (m) add(n, `color-${m[1]}`);
		if (has(`${n}-tint`)) add(n, `${n}-tint`);
		m = n.match(/^(color-[a-z]+)-\d+$/);
		if (m) add(`${m[1]}-on`, n);
	}
	for (const fg of names.filter((n) => /focus-ring|border-strong/.test(n))) for (const bg of backgrounds) add(fg, bg);
	return pairs;
}

function selfTest() {
	const white = parseColor("#ffffff").rgb;
	const black = parseColor("#000").rgb;
	console.assert(Math.abs(contrast(black, white) - 21) < 1e-9, "black on white is 21:1");
	console.assert(parseColor("oklch(1 0 0)").rgb.every((c) => Math.abs(c - 1) < 1e-3), "oklch white");
	console.assert(Math.abs(contrast(parseColor("#767676").rgb, white) - 4.54) < 0.01, "#767676 is 4.54:1");
	console.assert(deltaE(simulate(parseColor("#ff0000").rgb, CVD.deutan), simulate(parseColor("#00ff00").rgb, CVD.deutan)) < deltaE(parseColor("#ff0000").rgb, parseColor("#00ff00").rgb), "deutan pulls red and green together");
	console.log("self-test done (silence above means every assert passed)");
}

const [file, groupArg] = process.argv.slice(2);
if (file === "--self-test") {
	selfTest();
	process.exit(0);
}
if (!file) {
	console.error("usage: color-check.mjs <tokens.css> [categorical-prefix, default color-member-]\n       color-check.mjs --self-test");
	process.exit(2);
}

const themes = parseThemes(readFileSync(file, "utf8"));
const prefix = groupArg ?? "color-member-";
let failures = 0;
for (const [theme, vars] of Object.entries(themes)) {
	const names = Object.keys(vars);
	console.log(`\n## ${theme}\n\n| fg | bg | ratio | text 4.5 | ui 3.0 |\n|---|---|---|---|---|`);
	for (const [fg, bg] of pairsFor(names)) {
		const f = resolve(vars, fg);
		const b = resolve(vars, bg);
		if (!f || !b || f.alpha < 1 || b.alpha < 1) continue;
		const r = contrast(f.rgb, b.rgb);
		if (r < 3) failures++;
		console.log(`| ${fg} | ${bg} | ${r.toFixed(2)} | ${r >= 4.5 ? "pass" : "FAIL"} | ${r >= 3 ? "pass" : "FAIL"} |`);
	}
	const group = names.filter((n) => new RegExp(`^${prefix}\\d+$`).test(n)).map((n) => [n, resolve(vars, n)]).filter(([, c]) => c);
	if (group.length < 2) continue;
	console.log(`\n### ${prefix}* distinctness (closest pair, OKLab ΔE; under 0.08 is hard to tell apart)\n\n| vision | closest pair | ΔE |\n|---|---|---|`);
	for (const [vision, mat] of [["normal", null], ...Object.entries(CVD)]) {
		let best = [Infinity, "", ""];
		for (let i = 0; i < group.length; i++)
			for (let j = i + 1; j < group.length; j++) {
				const x = mat ? simulate(group[i][1].rgb, mat) : group[i][1].rgb;
				const y = mat ? simulate(group[j][1].rgb, mat) : group[j][1].rgb;
				const d = deltaE(x, y);
				if (d < best[0]) best = [d, group[i][0], group[j][0]];
			}
		console.log(`| ${vision} | ${best[1]} / ${best[2]} | ${best[0].toFixed(3)}${best[0] < 0.08 ? " LOW" : ""} |`);
	}
}
console.log(`\n${failures} pair(s) under 3:1.`);
