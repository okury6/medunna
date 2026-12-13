import { Config } from "@remotion/cli/config";
import fs from "fs";

Config.setVideoImageFormat("jpeg");
Config.setPublicDir("public");
// Ortamda hazır Chromium varsa onu kullan (indirme gerekmez)
const hazir = "/opt/pw-browsers/chromium_headless_shell-1243/chrome-headless-shell-linux64/chrome-headless-shell";
if (fs.existsSync(hazir)) Config.setBrowserExecutable(hazir);
