# Slime Cauldron

Game koleksi pixel art untuk jam Garmin bulat AMOLED. Langkah harian menjadi bahan, tiga bahan diracik di kuali, dan hasilnya dikoleksi di SlimeDex berisi 3.456 slime. Semuanya offline dan tanpa izin apa pun.

![Delapan layar utama](docs/img/layar.png)

*Gambar dibuat dari kode yang sama lewat alat uji pengganti (lihat Status verifikasi), bukan tangkapan simulator Garmin.*

- Spesifikasi dan keputusan produk: [docs/PRD.md](docs/PRD.md)
- Daftar 34 komponen slime: [docs/KATALOG.md](docs/KATALOG.md)

## Kontrol

| Aksi | Tombol | Sentuh |
|---|---|---|
| Ganti pilihan atau halaman | UP / DOWN | Geser, atau ketuk panah |
| Pilih, konfirmasi, BREW | START | Ketuk |
| Kembali | BACK | Geser ke kanan |
| Ganti filter album | Tahan UP | Ketuk tulisan filter |

## Kompilasi

Perlu Connect IQ SDK versi terbaru beserta file perangkatnya, dan sebuah developer key. SDK dan file perangkat diunduh lewat SDK Manager, yang meminta login akun Garmin dan persetujuan perjanjian developer.

```sh
# sekali saja: buat developer key, simpan baik-baik dan jangan di-commit
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt

# jalankan di simulator
connectiq
monkeyc -f monkey.jungle -d fr165 -o bin/SlimeCauldron.prg -y developer_key.der
monkeydo bin/SlimeCauldron.prg fr165

# uji unit
monkeyc -f monkey.jungle -d fr165 -o bin/uji.prg -y developer_key.der --unit-test
monkeydo bin/uji.prg fr165 -t

# paket untuk Connect IQ Store
monkeyc -e -r -f monkey.jungle -o bin/SlimeCauldron.iq -y developer_key.der
```

`monkeyc` akan memberi peringatan bahwa ikon 70×70 diperkecil di sebagian jam. Itu tidak menghentikan kompilasi.

## Status verifikasi

| Pemeriksaan | Status |
|---|---|
| Kompilasi `monkeyc` | **Belum dijalankan** |
| Uji unit `Toybox.Test` | 21 uji sudah ditulis, **belum dijalankan** di `Toybox.Test` |
| Simulator Connect IQ, termasuk Memory Viewer | **Belum dijalankan** |
| Jam fisik | **Belum dijalankan** |
| Ekspor `.iq` | **Belum dijalankan** |
| Nama fungsi dan konstanta `Toybox` | Semua ada di dokumentasi API resmi dan tidak ada yang usang; tertinggi butuh API 3.1.8 |
| Product ID di `manifest.xml` | 51 ID cocok dengan Device Reference resmi Garmin (24 Desember 2026): semuanya bulat, AMOLED, API 5.0 ke atas. **Belum** dicocokkan dengan SDK terpasang |

Karena SDK Garmin belum tersedia saat kode ditulis, logika dan tampilan diperiksa dengan alat uji pengganti: kode Monkey C diterjemahkan ke JavaScript lalu dijalankan di atas tiruan `Toybox`. Alat itu tidak ikut di repo ini. Hasilnya:

- 21 uji unit lolos dengan 25 benih acak.
- 27.648 gambar slime sama persis dengan acuan dari `tools/build_sprites.py`, dan ke-3.456 slime berbeda satu sama lain.
- 119.910 layar pada 360, 390, 416, 454, dan 466 px dalam EN dan ID: tidak ada teks yang terpotong bezel atau bertumpuk.
- Semua alur bisa dijalankan dengan tombol saja maupun sentuhan saja.
- Sekitar 197.000 aksi acak: tidak ada crash, data yang belum tersimpan, atau timer yang tertinggal.

Alat ini **tidak** membuktikan kompilasi, pemakaian memori, batas watchdog, ukuran font sistem di Glance, maupun rasa getaran. Itu semua masih perlu SDK dan jam asli.

Sesudah pemeriksaan di atas ada perubahan kecil yang **belum diuji ulang**: posisi judul layar, warna bar album, pengacakan drop di `StepEconomy.addDrops`, dan tanda kurung pada tiga cast tipe.

## Struktur

```
manifest.xml, monkey.jungle    konfigurasi proyek, 51 jam
source/core/                   logika game tanpa UI: codec, bitmask, langkah, racik, toko, simpanan
source/render/                 perakit slime dari komponen, bibir kuali, gelembung
source/ui/                     semua layar dan komponen bersama
source/glance/                 Glance prosedural
source/test/                   uji unit Toybox.Test
resources/, resources-ind/     string EN dan ID, font, data komponen slime
tools/                         pembuat sprite dan font (Python: pillow, fonttools)
docs/                          PRD, katalog komponen, gambar
```

Mengubah gambar slime: edit `tools/build_sprites.py`, lalu jalankan. Mengubah teks: edit `resources/strings/strings.xml` dan `resources-ind/strings/strings.xml` bersamaan.

Font Pixelify Sans dipakai dengan lisensi SIL OFL 1.1 (`resources/fonts/OFL.txt`).
