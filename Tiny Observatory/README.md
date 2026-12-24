# Tiny Observatory

Game koleksi langit malam pixel art untuk Garmin `fr165` / `fr165m` (Connect IQ, 100% offline, tanpa izin khusus).
Status: Fase 0-3 dari PRD v0.1.0 selesai. Fase 4 (simulator, jam fisik, ekspor `.iq`) belum.

## Build dan tes

Butuh Connect IQ SDK, profil perangkat `fr165` dari SDK Manager, dan developer key.

```sh
monkeyc -f monkey.jungle -d fr165 -o bin/app.prg -y developer_key.der -w
connectiq && monkeydo bin/app.prg fr165

monkeyc -f monkey.jungle -d fr165 -o bin/test.prg -y developer_key.der -w -t
monkeydo bin/test.prg fr165 -t
```

Di VS Code: buka folder ini, lalu `Monkey C: Run` atau `Monkey C: Run Tests`.

## Kontrol

| Layar | Up / Down | Swipe | Select / tap | Back |
|---|---|---|---|---|
| Teleskop | geser 1 sektor | semua arah menggeser sektor | Snap saat terkunci, selain itu menu | keluar |
| Star Atlas | objek sebelum / sesudah | ganti tab lensa | buka detail | kembali |
| Detail | - | - | pasang / lepas di Glance | kembali |
| Menu, Shop, Settings | pindah baris | pindah baris | pilih | kembali |

Tahan Up di teleskop juga membuka menu.

## Struktur

- `source/core`: aturan game tanpa UI (`StorageManager`, `StepEconomy`, `SkySectorEngine`, `Game`)
- `source/ui`: SCR-01 sampai SCR-05 dan layar tamat; `source/SkyGlanceView.mc`: SCR-00
- `source/tests`: unit test `Toybox.Test`
- `tools`: sumber sprite, katalog, dan teks. Setelah mengubahnya jalankan `python3 tools/build_assets.py` (butuh `pillow`), jangan edit hasilnya langsung
- `docs/OBJECTS.md`: 48 objek dan palet yang dikunci

## Keputusan di luar teks PRD

| Topik | Keputusan |
|---|---|
| Navigasi (Open Question 1) | 1 sumbu, 12 sektor |
| Foto duplikat (BR-004) | +5 Stardust, maksimal 5 kali per hari. Jepret tetap bebas |
| Objek baru (FR-003) | +15 Stardust |
| "Energi Jepret" di judul FR-003 | tidak dipakai |
| Isi langit | 6 objek per langit, diganti tiap hari atau setelah 3 Snap, jadi selalu ada minimal 4 sektor terisi |
| Objek langka | 3 nomor terakhir tiap lensa, bobot setengah, kembali penuh saat Clear Night |
| Star Radar | 1 radar = 1 penemuan baru; terpakai saat objek baru dijepret |
| API minimum | 4.2.1, karena `Dc.drawBitmap2` baru ada di versi itu |
| Font | Pixelify Sans; glyph `2`, `5`, `B`, `H` digambar ulang agar tidak tertukar dengan huruf lain |
| Langkah tengah malam (BR-001) | sesuai PRD: langkah setelah terakhir membuka app hingga tengah malam tidak terhitung |

Pixelify Sans berlisensi SIL OFL 1.1, lihat `tools/PixelifySans-OFL.txt`.
