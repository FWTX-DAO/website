// Encode a string as a QR code and write it as an SVG (one path, crisp modules).
// Runs on macOS's built-in JavaScript for Automation + CoreImage: nothing to install.
// Usage: osascript -l JavaScript qr.js <text> <out.svg>
ObjC.import('AppKit');
ObjC.import('CoreImage');

function run(argv) {
  if (argv.length !== 2) throw new Error('usage: osascript -l JavaScript qr.js <text> <out.svg>');
  const [text, out] = argv;
  const quiet = 4;         // quiet-zone modules on every side (QR spec minimum)
  const dark = '#0A0F1C';  // page navy; scanners need dark-on-light

  const filter = $.CIFilter.filterWithName('CIQRCodeGenerator');
  filter.setValueForKey($(text).dataUsingEncoding($.NSUTF8StringEncoding), 'inputMessage');
  filter.setValueForKey($('M'), 'inputCorrectionLevel');

  // One pixel per module. Read the modules back from a bitmap.
  const rep = $.NSBitmapImageRep.alloc.initWithCIImage(filter.outputImage);
  const w = Number(rep.pixelsWide), h = Number(rep.pixelsHigh);
  const rgb = $.NSColorSpace.genericRGBColorSpace;
  const grid = [];
  for (let y = 0; y < h; y++) {
    const row = [];
    for (let x = 0; x < w; x++) {
      row.push(Number(rep.colorAtXY(x, y).colorUsingColorSpace(rgb).redComponent) < 0.5);
    }
    grid.push(row);
  }

  // Trim CoreImage's own margin so the quiet zone is exactly `quiet` modules.
  let minX = w, minY = h, maxX = -1, maxY = -1;
  grid.forEach((row, y) => row.forEach((on, x) => {
    if (!on) return;
    minX = Math.min(minX, x); maxX = Math.max(maxX, x);
    minY = Math.min(minY, y); maxY = Math.max(maxY, y);
  }));
  const n = maxX - minX + 1;
  if (n < 21 || n !== maxY - minY + 1) throw new Error('unexpected QR bitmap');
  const size = n + quiet * 2;

  // Merge horizontal runs of dark modules into single rectangles.
  let d = '';
  for (let r = 0; r < n; r++) {
    for (let c = 0; c < n; c++) {
      if (!grid[minY + r][minX + c]) continue;
      let len = 1;
      while (c + len < n && grid[minY + r][minX + c + len]) len++;
      d += `M${c + quiet} ${r + quiet}h${len}v1h-${len}z`;
      c += len;
    }
  }

  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${size} ${size}" shape-rendering="crispEdges">` +
    `<rect width="${size}" height="${size}" fill="#fff"/><path fill="${dark}" d="${d}"/></svg>\n`;
  $(svg).writeToFileAtomicallyEncodingError(out, true, $.NSUTF8StringEncoding, null);
  return `${n}x${n} modules`;
}
