# RacePilot v2.2.3 - Store Upload Notes

> Superseded by `STORE_UPLOAD_v2.2.4.md`. Build v2.2.4 memakai pulse 300 ms dan gap 400 ms.

Paket: `bin/RacePilot-v2.2.3.iq`
Menggantikan v2.2.2. Perubahan utama: jarak pulse getar Behind Target supaya terasa tiga getaran terpisah.

## What's New (EN)

```
v2.2.3

- Behind Target alert now uses three clearly separated short vibrations, making it easier to tell apart from the normal lap alert.
- Larger Ahead/Behind and FINISHED text in the Standard layout, especially on Vivoactive 6.
- Auto Pause (RacePilot) from v2.2.1 is still available.
```

## What's New (ID)

```
v2.2.3

- Alert Behind Target sekarang memakai tiga getaran pendek yang lebih jelas terpisah, sehingga lebih mudah dibedakan dari lap alert biasa.
- Teks Ahead/Behind dan FINISHED di layout Standard lebih besar, terutama di Vivoactive 6.
- Auto Pause (RacePilot) dari v2.2.1 tetap tersedia.
```

## Upload checklist

- [x] Build `RacePilot-v2.2.3.iq`
- [x] Package berisi 85 PRG, manifest 2.2.3
- [x] Unit test vivoactive6 23/23 PASS
- [ ] Test getaran 180 ms pulse / 220 ms gap di Vivoactive 6 fisik
- [ ] Test FR165
- [ ] Upload package
- [ ] Isi What's New EN/ID
- [ ] Submit review
