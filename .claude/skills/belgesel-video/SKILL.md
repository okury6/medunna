---
name: belgesel-video
description: Tarih ya da gerçek olay belgeseli videosu (YouTube, 16:9) yaparken kullan; konu seçmekten araştırmaya, metne, görsel listesine, seslendirmeye ve Remotion ile kurguya kadar adım adım.
---

# Belgesel videosu (Claude Code ile)

Kullanıcı kurgu bilmiyor. Her aşamada ona **sadece seçim yaptır, işi sen yap**. Her aşama bitince kısa bir özet ver ve onay iste.

Proje klasörü: `belgesel/` (depo kökünde). Yardımcı betikler: `.claude/skills/belgesel-video/scripts/`.

## 0. Kurulum (ilk mesajda, kendin yap)

- `bash .claude/skills/belgesel-video/scripts/kurulum.sh` çalıştır. Betik şunları yapar, eksik olanı kullanıcıya sormadan kurar:
  - Node 20+ kontrolü.
  - `npx create-video@latest` **yerine** boş bir Remotion projesi: `npm i remotion @remotion/cli @remotion/google-fonts`.
  - ffmpeg, Python (numpy, faster-whisper).
  - Klasörler: `metin/`, `gorseller/`, `ses/`, `src/`, `out/`.
- Remotion tarayıcısı: ortamda hazır Chromium varsa `remotion.config.ts` içinde `Config.setBrowserExecutable(...)` ile ona bağla.
- Yazı tiplerini `public/fonts/` içine indir ve `@remotion/fonts` + `staticFile()` ile yükle. Render tarayıcısı internete çıkamayabilir; `@remotion/google-fonts` o zaman zaman aşımına düşer. Google Fonts kullanacaksan sadece `subsets: ["latin", "latin-ext"]` (Türkçe karakterler) yükle.
- Kurulumu doğrula: `cd belgesel && npx remotion render src/index.ts Deneme out/deneme.mp4`.

## 1. Konu listesi

- Merak uyandıran **8** belgesel konusu öner: gerçek, kaynağı bulunan, az bilinen ama tanıdık (ör. "küçük bir geminin bir donanmayı durdurması").
- Her konuya **tek cümlelik kanca** yaz.
- Kullanıcı beğenmezse yeni liste ver, eskileri tekrar etme.

## 2. Araştırma (asla atlama)

- Tarihleri, yerleri, kişileri, sayıları ve olay sırasını internetten topla; her bilginin yanına kaynağını yaz → `metin/arastirma.md`.
- Emin olmadığın bilgiyi metne koyma. **Uydurma kişi, tarih ya da sayı yasak.** Aynı bilgiyi **iki kaynakta** doğrula.

## 3. Süre ve metin

- Kullanıcıya süre sor (2, 5, 10 dk). Dakikada ~140 kelime say.
- Yapı: ilk cümle merak sorusu ya da sahne ("Mart 1915, ay ışığı bile yok."), sonra gerilim yükselir, en büyük an ortanın sonunda, kapanışta tek cümlelik anlam.
- Kısa ve uzun cümleleri karıştır. **Her paragraf bir görsel sahnedir.**
- Metni `metin/metin.md`'ye yaz, kullanıcı beğenene kadar düzelt. Kelime sayısını `wc -w` ile kontrol et.

## 4. Görsel listesi

- Her paragraf için 1-3 görsel planla, sırayla numarala: `01_nusret_gece.jpg` gibi. Listeyi `metin/gorsel_listesi.md`'ye yaz.
- Her görselin yanına ya:
  - **YZ KOMUTU**: görsel üretici için hazır İngilizce komut ("1915 archival photo style, film grain, sepia" gibi), ya da
  - **İNTERNETTE ARA**: tam arama terimi + önerilen site (Wikimedia Commons, Library of Congress, Europeana, ulusal kütüphane arşivleri).
- Arşiv fotoğraflarında lisansı kontrol et (**kamu malı tercih**), lisansı listeye yaz.
- Kullanıcı görselleri bu isimlerle `gorseller/` içine kaydedip parça parça yükler (tek mesajda yükleme sınırı var).

## 5. Seslendirme

- ElevenLabs bağlıysa metni cümle cümle ya da 2-3 cümlelik parçalarla okut; ağır, gerilimli belgesel tonu, gerekirse ton etiketi ekle.
- Bağlı değilse kullanıcının kendi kaydını iste. Her parçayı `ses/` içine sırayla koy: `ses/01.mp3`, `ses/02.mp3` …
- Kelime zamanlarını çıkar: `python3 .claude/skills/belgesel-video/scripts/kelime_zamanlari.py ses/ src/zamanlar.json` (faster-whisper, Türkçe).
- Sahne geçişlerini kelimelere bağla (sahne başlangıcı = o paragrafın ilk kelimesinin zamanı).

## 6. Kurgu (Remotion, 60 fps, 1920×1080)

- Sinema bantları (üst/alt siyah), film greni, hafif titreşim, vinyet, sepya renk.
- Arşiv fotoğrafları **Ken Burns** ile yavaşça yaklaşır; **hiçbir kare durmaz**.
- Olay bir yerde geçiyorsa **stilize animasyonlu harita** çiz (SVG): kıyılar, yer adları, rotalar, sayılar (ör. 26 mayın tek tek yerleşir).
- Tarih kartları ("18 MART 1915"), sayaçlar ve etiketler **kısa ve büyük**.
- Patlama gibi büyük anlarda: önce müzik **0,4 sn susar**, sonra beyaz flaş + patlama sesi (build and drop). Videoda **en fazla 2-3 kez**.
- Müzik konuşmanın **~11 dB altında**, final **-14 LUFS**:
  `bash .claude/skills/belgesel-video/scripts/ses_normalize.sh out/video.mp4 out/video_final.mp4`

## 7. Parça parça üret

- Uzun videoyu tek seferde yapma: metni ve sesi **~2 dakikalık parçalara** böl, her seferinde bir parça kurgula ve render et (`out/parca_01.mp4` …), sonra birleştir:
  `bash .claude/skills/belgesel-video/scripts/birlestir.sh out/video.mp4 out/parca_*.mp4`
- Her video için **YENİ sohbet** aç ve bu skill'i tekrar ver; uzun sohbet kullanım hakkını ve hafızayı yer.

## 8. Düzeltme

- Kullanıcı bir yeri beğenmezse (renk, ses efekti, geçiş, hareket) **sadece o sahneyi** değiştir ve **sadece o parçayı** yeniden render et, sonra yeniden birleştir.

## Faydalı bağlantılar

- Remotion belgeleri: https://www.remotion.dev/docs
- Remotion Google Fonts: https://www.remotion.dev/docs/google-fonts/
- faster-whisper: https://github.com/SYSTRAN/faster-whisper
- ElevenLabs: https://elevenlabs.io/docs
- Wikimedia Commons (kamu malı görseller): https://commons.wikimedia.org
- Library of Congress (fotoğraf arşivi): https://www.loc.gov/pictures/
- Europeana: https://www.europeana.eu
- ffmpeg loudnorm filtresi: https://ffmpeg.org/ffmpeg-filters.html#loudnorm
