const fs = require("fs");
const path = require("path");
const { spawnSync } = require("child_process");

const projectRoot = path.resolve(__dirname, "..");
const chromeCandidates = [
  "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe",
  "C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe",
];

const chrome = chromeCandidates.find((candidate) => fs.existsSync(candidate));
if (!chrome) {
  throw new Error("Nie znaleziono Google Chrome.");
}

const jobs = [
  ["google_play/icon_512.html", "google_play/icon_512x512.png", 512, 512],
  ["google_play/feature_graphic.html", "google_play/feature_graphic_1024x500.png", 1024, 500],
  ["google_play/screen_1_1080x1920.html", "google_play/screen_1_1080x1920.png", 1080, 1920],
  ["google_play/screen_2_1080x1920.html", "google_play/screen_2_1080x1920.png", 1080, 1920],
  ["google_play/screen_3_1080x1920.html", "google_play/screen_3_1080x1920.png", 1080, 1920],
  ["ads/fb_feed_1080x1080.html", "ads/fb_feed_1080x1080.png", 1080, 1080],
  ["ads/fb_story_1080x1920.html", "ads/fb_story_1080x1920.png", 1080, 1920],
];

function readPngSize(filePath) {
  const data = fs.readFileSync(filePath);
  if (data.length < 24 || data.toString("ascii", 1, 4) !== "PNG") {
    throw new Error(`Nieprawidlowy PNG: ${filePath}`);
  }
  return [data.readUInt32BE(16), data.readUInt32BE(20)];
}

for (const [htmlRelative, pngRelative, width, height] of jobs) {
  const htmlPath = path.join(__dirname, htmlRelative);
  const pngPath = path.join(__dirname, pngRelative);
  fs.mkdirSync(path.dirname(pngPath), { recursive: true });

  const profile = path.join(projectRoot, ".copilot", "chrome-profile-render");
  fs.mkdirSync(profile, { recursive: true });

  const args = [
    "--headless=new",
    "--no-sandbox",
    "--disable-gpu",
    "--disable-dev-shm-usage",
    "--hide-scrollbars",
    "--force-device-scale-factor=1",
    `--user-data-dir=${profile}`,
    `--window-size=${width},${height}`,
    `--screenshot=${pngPath}`,
    `file:///${htmlPath.replace(/\\/g, "/")}`,
  ];

  const result = spawnSync(chrome, args, {
    cwd: projectRoot,
    encoding: "utf8",
    timeout: 120000,
  });

  if (result.error || result.status !== 0) {
    throw new Error(`Render failed: ${pngRelative}\n${result.error || result.stderr || ""}`);
  }
  if (!fs.existsSync(pngPath)) {
    throw new Error(`Nie utworzono pliku: ${pngPath}`);
  }

  const [actualWidth, actualHeight] = readPngSize(pngPath);
  if (actualWidth !== width || actualHeight !== height) {
    throw new Error(
      `Nieprawidlowy rozmiar ${pngRelative}: ${actualWidth}x${actualHeight}, oczekiwano ${width}x${height}`,
    );
  }

  console.log(`${pngRelative}: ${actualWidth}x${actualHeight}`);
}
