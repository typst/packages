// SPDX-License-Identifier: MIT
// jpfun.typ —— jpFun 简谱引擎的 Typst 封装
// 中文字体：用系统可变字体 Noto Serif SC，通过 SVG 的 font-weight="500" 取 Medium 字重；
//   家族名不写 "Medium" 后缀（Typst 内嵌的 resvg 按家族名匹配，认不出带后缀的名字）。
// 换气符 𝆫（U+1D1AB）：Noto Serif SC 不含该字形，追加 'Segoe UI Symbol'
//   作后备字体，让 resvg 直接画出 jpFun 原生的换气符字形。
// 谱面字号由 head 里的 @set(fontsize=28px) 控制。
// pad-x：把 SVG 画布左右各扩出 pad-x 像素，让超长的夹白能伸进页面边缝，
//   而谱面本身的比例与位置保持不变（由 aria() 反向补偿）。
#import "@preview/ctxjs:0.3.1"
#import ctxjs.load
#import ctxjs.ctx

#let _intl-polyfill = "if (typeof globalThis.Intl === 'undefined') { globalThis.Intl = { NumberFormat: function() { this.format = (n) => String(n); } }; }; undefined"

// 1) 扩展 SVG 画布左右边界，容纳 jpFun 中溢出的夹白文字；
// 2) 给中文 <text> 补 font-weight="500"（resvg 据此把可变字体 wght 轴设为 500，
//    否则唱词会以最细的 ExtraLight 呈现）。内联在此，无需额外的 vendor/svg-fix.js。
#let _fix-svg = ```
function fixSvg(svg, padX, padTop) {
  var i = svg.indexOf('<svg');
  var j = svg.indexOf('>', i);
  var attrs = svg.slice(i + 4, j);
  var wm = /width="([\d.]+)"/.exec(attrs);
  var hm = /height="([\d.]+)"/.exec(attrs);
  var vm = /viewBox="([\d.-]+) ([\d.-]+) ([\d.-]+) ([\d.-]+)"/.exec(attrs);
  if (wm && hm && vm) {
    var w = parseFloat(wm[1]);
    var h = parseFloat(hm[1]);
    var nw = w + 2 * padX;
    var nh = h + padTop;
    attrs = attrs.replace(/width="[^"]*"/, 'width="' + nw + '"')
                 .replace(/height="[^"]*"/, 'height="' + nh + '"')
                 .replace(/viewBox="[^"]*"/, 'viewBox="' + (parseFloat(vm[1]) - padX) + ' ' + (parseFloat(vm[2]) - padTop) + ' ' + nw + ' ' + (parseFloat(vm[4]) + padTop) + '"');
    svg = svg.slice(0, i + 4) + attrs + svg.slice(j);
  }
  var parts = svg.split('<text');
  for (var k = 1; k < parts.length; k++) {
    var part = parts[k];
    var end = part.indexOf('>');
    if (end < 0) continue;
    var ta = part.slice(0, end);
    if (ta.indexOf("'方正宋三_GBK'") >= 0 && ta.indexOf('font-weight=') < 0) {
      ta += ' font-weight="500"';
    }
    // resvg 不会为没有 italic 轴的中文字体合成斜体，这里用 skewX 模拟浏览器斜体
    if (ta.indexOf('font-style="italic"') >= 0 && ta.indexOf('transform=') < 0) {
      var ym = /y="([\d.-]+)"/.exec(ta);
      var y = ym ? parseFloat(ym[1]) : 0;
      var dx = y * Math.tan(14 * Math.PI / 180);
      ta += ' transform="translate(' + dx.toFixed(2) + ',0) skewX(-14)"';
    }
    parts[k] = ta + '>' + part.slice(end + 1);
  }
  return parts.join('<text');
}
```.text

// 换气符 𝆫：源文件保留 jpFun 原生写法 @text("𝆫",size=1.5em)。
// 但 Typst 的 ctxjs 没有 canvas，jpFun 的近似测宽把该字符按 1em（42px）计，
// 而浏览器中 Segoe UI Symbol 的原生字宽仅 12px，导致谱面多出约 30px 的空档。
// 这里在编译前用 @adjust 把左侧占位内缩 21px（锚点处）、右侧内缩 10px（保留约 12px 间隙），
// 再 dx=21px 抵消绘制位移，使字形位置不变而水平占位从 55.6px 收到约 24.6px。
#let _fix-breath = ```
function compactBreath(src) {
  return src.replace(/@text\(\s*"𝆫"\s*,\s*size\s*=\s*1\.5em\s*\)/g,
    '@adjust(@text("𝆫",size=1.5em),dl=-21px,dr=-10px,dx=21px)');
}
```.text

#let _ctx = ctxjs.new-context(load: (
  load.eval(_intl-polyfill),
  load.eval(read("vendor/jpfun.min.js") + "\n;undefined"),
  load.eval(_fix-svg),
  load.eval(_fix-breath),
  load.eval("function renderJpfun(src, padX, padTop) { const c = globalThis.jpfun.compileScore(compactBreath(src)); return globalThis.jpfun.renderLayoutPagesToSvg(c.layout).map(s => fixSvg(s, padX, padTop)); }"),
))

#let jianpu(source, width: 760, fill-ratio: 1, image-width: 100%, pad-x: 135, pad-top: 18) = {
  let head = "@page(width=" + str(width) + "px, height=0px, top=0px, bottom=0px, left=0px, right=0px, fillRatio=" + str(fill-ratio) + ")\n@set(font=\"'Noto Serif SC', '方正宋三_GBK', 'Segoe UI Symbol'\", text.lineheight=2, text.align=left, numberfont=\"'Palatino Linotype', 'Noto Serif SC'\")\n@set(fontsize=28px,br.gap=2.3em)"
  let svgs = ctxjs.ctx.call-function(_ctx, "renderJpfun", (head + source, pad-x, pad-top))
  for svg in svgs { image(bytes(svg), format: "svg", width: image-width) }
}
