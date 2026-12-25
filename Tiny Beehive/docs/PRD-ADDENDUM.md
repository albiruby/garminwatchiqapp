# Tiny Beehive: Adendum PRD 0.1.0

Keputusan dan angka yang dipakai kode v0.1.0. Semua angka berstatus `PROPOSED`.

## Keputusan atas Open Questions

| Pertanyaan | Keputusan |
|---|---|
| 7 atau 19 sel | 7 sel (1 Ratu + 6 madu) |
| Perangkat | `fr165` dan `fr165m` dulu |
| Nama | Tiny Beehive |
| Minimum API level | 4.2.0; semua fungsi yang dipakai tersedia sejak 4.0.0 atau lebih awal |

## Aturan tambahan

- **Cadangan Nektar.** Nektar yang tidak muat disimpan di `storedNectar` dan mengisi sel lagi setelah panen. Sel Ratu menampilkannya sebagai `+N` sel penuh.
- **Hari tanpa membuka app.** Langkahnya diambil dari riwayat jam, paling lama 7 hari. Instalasi pertama hanya menghitung langkah hari itu.
- **Roll madu** dilakukan per sel yang dipanen (BR-003: madu baru berbobot 3, duplikat 1).
- **Sel diisi berurutan**, satu per satu.
- **Menetaskan** selalu memberi lebah yang belum dimiliki dari taman aktif.
- **Lebah terbang** 1 sampai 3. Memilih lebah keempat menggantikan yang paling lama dipilih.
- **Night Nectar:** x1,5 di Night Garden pukul 20.00-04.59.
- **Reset Save** mempertahankan pilihan getar, tema, dan hitungan langkah hari ini agar langkah tidak dibayar dua kali.

## Ekonomi

| Hal | Nilai |
|---|---|
| Panen per sel | 10 Honey Drops, atau 20 bila madunya baru |
| Buka taman | Meadow 0, Berry Grove 150, Night Garden 300, Cloud Peak 500 |
| Telur per taman | 40 / 60 / 80 / 100 |
| Upgrade level 1-5 | 50 / 100 / 150 / 200 / 250 |
| Langkah per sel, level 0-5 | 500 / 416 / 357 / 312 / 250 / 200 |

Simulasi 40 permainan dengan 8.000 langkah per hari: koleksi lengkap dalam 10 hari.
Ubah di `source/logic/HiveLogic.mc` dan `source/logic/StepEconomy.mc`.

## Persyaratan fungsional tambahan

**FR-006 Flower Gardens (Must Have).** Given taman terkunci dan saldo cukup, When Select ditekan, Then harga dipotong sekali, taman terbuka permanen dan langsung aktif. Given saldo kurang, Then tidak ada yang berubah dan kekurangannya tampil.

**FR-007 Nursery & Upgrades (Must Have).** Given masih ada lebah yang belum menetas di taman aktif dan saldo cukup, When Select ditekan, Then satu lebah baru tercatat permanen dan tampil di SCR-02. Upgrade berhenti di level 5.

**FR-008 Settings (Must Have).** Dibuka dari menu bawah SCR-01. Getar dan tema tersimpan seketika. Reset Save meminta konfirmasi dua kali; Back membatalkan di tiap tahap.

**FR-009 Golden Hive (Must Have, SCR-07).** Given 36 madu dan 24 lebah terkumpul, When kartu hasil terakhir ditutup, Then layar Golden Hive! tampil satu kali.

## Field persistensi tambahan

`storedNectar` (int, 100 = satu sel penuh), `hiveTheme` (0-2), `goldenSeen` (bool). `schemaVersion` tetap 1.
