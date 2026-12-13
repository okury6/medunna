"""ses/ klasöründeki parçaları sırayla okuyup kelime zamanlarını JSON'a yazar.
Kullanım: python3 kelime_zamanlari.py ses/ src/zamanlar.json [model]"""
import json, sys, pathlib, subprocess
from faster_whisper import WhisperModel

ses_dir = pathlib.Path(sys.argv[1]); cikti = pathlib.Path(sys.argv[2])
model_adi = sys.argv[3] if len(sys.argv) > 3 else "small"
model = WhisperModel(model_adi, device="cpu", compute_type="int8")

def sure(p):
    out = subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                                   "-of", "csv=p=0", str(p)])
    return float(out.strip())

sonuc, ofset = [], 0.0
for p in sorted(x for x in ses_dir.iterdir() if x.suffix.lower() in {".mp3", ".wav", ".m4a"}):
    segs, _ = model.transcribe(str(p), language="tr", word_timestamps=True)
    kelimeler = [{"kelime": w.word.strip(), "bas": round(ofset + w.start, 3), "son": round(ofset + w.end, 3)}
                 for s in segs for w in (s.words or [])]
    d = sure(p)
    sonuc.append({"dosya": p.name, "bas": round(ofset, 3), "sure": round(d, 3), "kelimeler": kelimeler})
    ofset += d
cikti.write_text(json.dumps(sonuc, ensure_ascii=False, indent=1), encoding="utf-8")
print(f"{len(sonuc)} parça, toplam {ofset:.1f} sn -> {cikti}")
