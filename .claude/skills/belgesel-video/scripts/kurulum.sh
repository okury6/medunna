#!/usr/bin/env bash
# Belgesel projesi kurulumu: belgesel/ altında boş Remotion projesi + araçlar.
set -euo pipefail
KOK="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
PROJE="$KOK/belgesel"

# Node 20+
NODE_MAJOR=$(node -v 2>/dev/null | sed 's/v\([0-9]*\).*/\1/' || echo 0)
if [ "${NODE_MAJOR:-0}" -lt 20 ]; then
  echo "Node 20+ gerekli, kuruluyor..."
  curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && apt-get install -y nodejs
fi

# ffmpeg
command -v ffmpeg >/dev/null || { apt-get update && apt-get install -y ffmpeg; }

# Python paketleri
python3 -c "import numpy" 2>/dev/null || pip install numpy
python3 -c "import faster_whisper" 2>/dev/null || pip install faster-whisper

mkdir -p "$PROJE"/{metin,gorseller,ses,src,out,public/fonts}
# Yazı tipini yerele indir (render tarayıcısı vekil sunucuyu kullanmayabilir)
for w in Regular Bold; do
  [ -f "$PROJE/public/fonts/OldStandard-$w.ttf" ] || curl -sfL -o "$PROJE/public/fonts/OldStandard-$w.ttf" \
    "https://raw.githubusercontent.com/google/fonts/main/ofl/oldstandardtt/OldStandard-$w.ttf"
done
cd "$PROJE"

[ -f package.json ] || cat > package.json <<'JSON'
{
  "name": "belgesel",
  "private": true,
  "scripts": {
    "studio": "remotion studio src/index.ts",
    "render": "remotion render src/index.ts"
  }
}
JSON
[ -d node_modules/remotion ] || npm i remotion @remotion/cli @remotion/google-fonts @remotion/fonts react react-dom

[ -f remotion.config.ts ] || cat > remotion.config.ts <<'TS'
import { Config } from "@remotion/cli/config";
import fs from "fs";

Config.setVideoImageFormat("jpeg");
Config.setPublicDir("public");
// Ortamda hazır Chromium varsa onu kullan (indirme gerekmez)
const hazir = "/opt/pw-browsers/chromium_headless_shell-1243/chrome-headless-shell-linux64/chrome-headless-shell";
if (fs.existsSync(hazir)) Config.setBrowserExecutable(hazir);
TS

[ -f tsconfig.json ] || cat > tsconfig.json <<'JSON'
{
  "compilerOptions": {
    "target": "ES2020", "module": "ESNext", "moduleResolution": "Bundler",
    "jsx": "react-jsx", "strict": true, "skipLibCheck": true, "esModuleInterop": true
  }
}
JSON

[ -f src/index.ts ] || cat > src/index.ts <<'TS'
import { registerRoot } from "remotion";
import { Root } from "./Root";
registerRoot(Root);
TS

[ -f src/Root.tsx ] || cat > src/Root.tsx <<'TSX'
import { Composition } from "remotion";
import { Deneme } from "./Deneme";

export const Root: React.FC = () => (
  <Composition id="Deneme" component={Deneme} durationInFrames={180} fps={60} width={1920} height={1080} />
);
TSX

[ -f src/Deneme.tsx ] || cat > src/Deneme.tsx <<'TSX'
import { AbsoluteFill, interpolate, staticFile, useCurrentFrame } from "remotion";
import { loadFont } from "@remotion/fonts";

// Yazı tipi yerelden yüklenir (render tarayıcısı internete çıkmayabilir)
const fontFamily = "Old Standard TT";
loadFont({ family: fontFamily, url: staticFile("fonts/OldStandard-Regular.ttf"), weight: "400" });
loadFont({ family: fontFamily, url: staticFile("fonts/OldStandard-Bold.ttf"), weight: "700" });

// Kurulum testi: sinema bantları + vinyet + sepya tarih kartı
export const Deneme: React.FC = () => {
  const f = useCurrentFrame();
  const opacity = interpolate(f, [0, 40], [0, 1], { extrapolateRight: "clamp" });
  const scale = interpolate(f, [0, 180], [1, 1.06]);
  return (
    <AbsoluteFill style={{ background: "#2b2118", justifyContent: "center", alignItems: "center" }}>
      <div style={{ fontFamily, fontWeight: 700, color: "#e8d9b5", fontSize: 140, letterSpacing: 8, opacity, transform: `scale(${scale})` }}>
        18 MART 1915
      </div>
      <AbsoluteFill style={{ boxShadow: "inset 0 0 300px rgba(0,0,0,0.85)" }} />
      <div style={{ position: "absolute", top: 0, left: 0, right: 0, height: 130, background: "black" }} />
      <div style={{ position: "absolute", bottom: 0, left: 0, right: 0, height: 130, background: "black" }} />
    </AbsoluteFill>
  );
};
TSX

[ -f .gitignore ] || printf 'node_modules/\nout/\n' > .gitignore
echo "Kurulum tamam: $PROJE"
