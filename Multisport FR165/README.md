# Aquathlon 165 — UI Polish v2 (FR165 390×390)

![Aquathlon 165 ready screen](<docs/screens/aquathlon-ready.png>)

Perbaikan UI/UX berdasarkan tangkapan layar simulator FR165:
- **Kalibrasi font FR165:** Mengganti `FONT_NUMBER_HOT` di kotak 3-baris menjadi `FONT_NUMBER_MEDIUM` / `FONT_NUMBER_MILD` agar tidak menabrak garis pembatas atau label.
- **Auto-sized GPS Badge:** Menggunakan `dc.getTextWidthInPixels()` dan `dc.getFontHeight()` agar titik status GPS dan teks `GPS WAIT / GPS LOCK` punya *padding* rapi tanpa bertumpuk.
- **Toast bersih:** Menghapus kotak toast tengah saat pindah leg (karena layar sudah otomatis berganti); toast kini berupa *pill* ringkas di bagian atas hanya untuk event dalam leg (Auto-Lap 1 km, GPS Locked, Manual Lap).
- **Redesign T1 & T2:** Menggunakan grid T-divider warna amber yang serasi dengan grid merah Run dan garis biru Swim (`T1/T2 Timer` di atas, `TOTAL | RUN 1/SWIM` di tengah, `HR` atau `GPS` badge di bawah).
