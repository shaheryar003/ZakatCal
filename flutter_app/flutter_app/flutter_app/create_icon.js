const fs = require('fs');

const svg = `<?xml version="1.0" encoding="UTF-8"?>
<svg width="512" height="512" xmlns="http://www.w3.org/2000/svg">
  <rect width="512" height="512" fill="#C9A84C"/>
  <text x="256" y="340" font-family="Arial, sans-serif" font-size="280" font-weight="bold" fill="white" text-anchor="middle">ز</text>
</svg>`;

fs.writeFileSync('./flutter_app/assets/icon.svg', svg);
console.log('SVG icon created');
