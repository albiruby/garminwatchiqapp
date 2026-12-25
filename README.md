# Garmin

Koleksi project Garmin Connect IQ + tooling data aktivitas. Satu folder per project.

| Folder | Project | Keterangan |
|---|---|---|
| [`Goals Watchface/`](Goals%20Watchface/) | **PULSEFORM** | Activity-goal watch face, Forerunner 165 (390×390 AMOLED) |
| [`RacePilot/`](RacePilot/) | **RacePilot** | Race-pacing data field: lap pace, projected finish, need pace |
| [`Restora/`](Restora/) | **RESTORA** | Guided recovery sessions di jam |
| [`WatchCraft/`](WatchCraft/) | **WatchCraft** | Studio watch face + data field (web + Connect IQ) |
| [`Batik Watchface/`](Batik%20Watchface/) | **NUSANTARA** | Batik watch faces: Kawung, Megamendung, Parang |
| [`Fish Tank App/`](Fish%20Tank%20App/) | **FISH TANK** | Pocket aquarium device app: lari jadi koin untuk akuarium |
| [`Yuzu Onsen/`](Yuzu%20Onsen/) | **YUZU ONSEN** | Cozy onsen device app: langkah jadi Yuzu, 36 tamu hewan, napas satu menit |
| [`Multisport FR165/`](Multisport%20FR165/) | **AQUATHLON 165** | Aquathlon watch app FR165: swim, T1, run, T2 |
| [`PawTrail/`](PawTrail/) | **PAWTRAIL** | Cozy cat sanctuary: adopt, play, build, seasonal events |
| [`Tiny Reef - Aquarium Watchface/`](Tiny%20Reef%20-%20Aquarium%20Watchface/) | **TINY REEF** | Pixel-art aquarium watch face with step-reactive reef |
| [`Tiny Beehive/`](Tiny%20Beehive/) | **TINY BEEHIVE** | Pixel-art sarang lebah device app + Glance: langkah jadi Nektar untuk 36 madu dan 24 lebah |
| [`Kaiten Sushi Mini/`](Kaiten%20Sushi%20Mini/) | **KAITEN SUSHI MINI** | Game sushi berputar FR165: langkah jadi bahan, 48 menu, 16 tamu hewan |
| [`Tiny Observatory/`](Tiny%20Observatory/) | **TINY OBSERVATORY** | Game koleksi langit malam pixel art FR165: geser lensa, jepret 48 objek |
| [`Tiny Vinyl Shop/`](Tiny%20Vinyl%20Shop/) | **TINY VINYL SHOP** | Pixel-art turntable: langkah harian jadi token untuk koleksi 48 vinyl |
| [`Pixel Summit/`](Pixel%20Summit/) | **PIXEL SUMMIT** | Watch app FR165: langkah dan lantai jadi pendakian 12 gunung pixel |
| [`Sweat Rocket/`](Sweat%20Rocket/) | **SWEAT ROCKET** | Pixel-art space game FR165: jarak dan kalori jadi bahan bakar roket |
| [`Pocket Bento/`](Pocket%20Bento/) | **POCKET BENTO** | Pixel-art bento box watch app: langkah jadi koin untuk memasak 48 lauk |
| [`Swole Duck Gym/`](Swole%20Duck%20Gym/) | **SWOLE DUCK GYM** | Game atlet bebek cross-training FR165: workout jadi stat (baru logika inti, belum ada layar) |
| [`Barkwood/`](Barkwood/) | **BARKWOOD** | Game koleksi 555 anjing ras asli: langkah jadi jejak, Zoomies, lawan raksasa, petualangan tim (belum dites di jam) |

> `API-Key-Data-Fetch/` dan `WorkoutMCP/` tetap ada di lokal tapi tidak ikut repo ini.

## PULSEFORM
Activity-goal watch face: 6 faces, 4 looks, goal track dengan skala dan jarum.

[![PULSEFORM](docs/previews/pulseform.jpg)](Goals%20Watchface/)

## RacePilot
Race pace predictor: lap pace, projected finish dan pace yang masih dibutuhkan.

[![RacePilot](docs/previews/racepilot.jpg)](RacePilot/)

## RESTORA
Guided recovery sessions di jam.

[![RESTORA](docs/previews/restora.jpg)](Restora/)

## WatchCraft
Studio untuk mendesain watch face dan data field, dari canvas sampai `.prg`.

[![WatchCraft](docs/previews/watchcraft.jpg)](WatchCraft/)

## NUSANTARA Batik
Kawung, Parang dan Mega Mendung: motif batik yang terisi seiring langkah menuju target harian.

[![NUSANTARA](docs/previews/batik-watchface.jpg)](Batik%20Watchface/)

## FISH TANK
Akuarium pixel-art di pergelangan tangan. Lari dengan app Run bawaan Garmin menghasilkan koin (100 m = 1 koin) untuk merawat, mengoleksi dan mendekorasi akuarium. 3 art style, 6 tema, 36 spesies, quest, liga dan mini-game.

[![FISH TANK](docs/previews/fish-tank.jpg)](Fish%20Tank%20App/)

## YUZU ONSEN
Kapibara berendam di onsen pixel-art yang mengikuti bezel jam. Langkah harian jadi Yuzu untuk camilan dan dekorasi, dan 36 tamu hewan datang sesuai waktu, musim, dekorasi, dan camilannya. Belum dites di simulator atau jam.

[![YUZU ONSEN](docs/previews/yuzu-onsen.jpg)](Yuzu%20Onsen/)

## AQUATHLON 165
Aquathlon watch app untuk Forerunner 165: swim, T1, run, dan T2 dengan auto-lap, GPS badge, dan transition grid.

[![AQUATHLON 165](docs/previews/multisport-fr165.jpg)](Multisport%20FR165/)

## PAWTRAIL
Cozy cat sanctuary: adopsi kucing, feed, groom, play, bangun ruang, seasonal events, dan mini-games.

[![PAWTRAIL](docs/previews/pawtrail.jpg)](PawTrail/)

## TINY REEF
Aquarium pixel-art: 3 tema, 6 ikan, reef 5 tahap yang bereaksi ke langkah, dan AOD AMOLED.

[![TINY REEF](docs/previews/tiny-reef.jpg)](Tiny%20Reef%20-%20Aquarium%20Watchface/)

## Aturan

- **API key tidak pernah di-commit.** `API-Key-Data-Fetch/garmin-api-key.txt`, `*.der`, `*.pem`, dan `.env` di-ignore di root `.gitignore`.
- Build output (`bin/`, `build/`, `node_modules/`, `.venv/`, `.next/`) tidak ikut repo.
- Gambar preview di `docs/previews/` dibuat dari screenshot dan store art milik project masing-masing.
- Tiap project Connect IQ di-build dari foldernya sendiri, misal:

```powershell
cd "Goals Watchface"
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\PulseForm.prg -y <developer_key>.der
```
