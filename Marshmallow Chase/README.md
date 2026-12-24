# Marshmallow Chase (Garmin Connect IQ Watch App)

Game motivasi gerak harian bergaya pixel art untuk Forerunner 165 (390×390 AMOLED). Monster marshmallow maju mengikuti jam, pelari maju mengikuti langkah harian. Tertangkap hanya berarti dipeluk: koin, skin, dan monster tidak pernah hilang. 100% offline, tanpa izin khusus.

## Status: v0.1.0, Fase 0 dan 1
Baru logika permainan dan unit test. Layar masih sementara; Chase Track, Glance, sprite, Closet, dan Settings belum dibuat.

**Pengujian sejauh ini**
* Lolos kompilasi SDK 9.3.1 dengan `-l 3`, tetapi tanpa target perangkat (`-d fr165` belum dicoba).
* 25 unit test lolos di penerjemah Monkey C ke JavaScript, bukan di simulator Garmin.
* Belum diuji di simulator maupun jam fisik.

## Isi
| File | Isi |
|---|---|
| `docs/FASE-0.md` | Katalog 24 skin dan 6 monster, ekonomi, palet, keputusan atas PRD |
| `source/ChaseMath.mc` | Posisi, jarak, dan status `SAFE`/`CLOSE`/`HUGGED` |
| `source/DailyChestEngine.mc` | Pergantian hari, Escape Streak, peti harian, undian skin |
| `source/StorageManager.mc`, `SaveData.mc` | Penyimpanan dan pemulihan data rusak |
| `source/Catalog.mc`, `Palette.mc`, `DateKey.mc` | Data koleksi, warna, tanggal |
| `test/` | Unit test `Toybox.Test`, hanya ikut dikompilasi dengan `-t` |

## Build dan test via CLI
```powershell
cd "Marshmallow Chase"
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\MarshmallowChase.prg -y <developer_key>.der -l 3 -w

# Unit test: buka simulator dulu
& "$sdk\bin\connectiq.bat"
& "$sdk\bin\monkeyc.bat" -d fr165 -f monkey.jungle -o bin\MarshmallowChaseTest.prg -y <developer_key>.der -l 3 -w -t
& "$sdk\bin\monkeydo.bat" bin\MarshmallowChaseTest.prg fr165 -t
```
