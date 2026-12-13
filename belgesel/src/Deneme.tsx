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
