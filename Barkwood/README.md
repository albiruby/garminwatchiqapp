# Barkwood

A dog-collecting game for round AMOLED Garmin watches. Real steps uncover trails, every trail leads to a dog, and the dogs you befriend live together on the home screen. All 555 dogs are real breeds.

![Zoomies and the giant dog](docs/preview-wild.png)
![Outings, agility and daily goals](docs/preview-gameplay.png)
![Home screens by region](docs/preview.png)

The pictures are composed from the game's own art; they are not simulator captures.

**Status:** builds for 17 watches. An early version (breed book, saving, all sheets) ran in the simulator. The 32-frame dogs, Zoomies, giant, outings, agility and goals have only been compiled and checked by calculation, not run in the simulator or on a watch.

## Play

- **Home**: your favourite and up to four more of the pack. Tap a dog to pet it. START, or the yellow button, follows a trail. UP or DOWN opens the menu.
- **Meet a dog**: it thinks of a ball, a treat or a trick. Press while the same picture is lit. Three hits and it joins you, three misses and it wanders off.
- **Trails**: one for every 500 steps, days with the app closed included. A good game of fetch adds one, up to five a day.
- **Zoomies**: an endless run. Friends join the train, a hurdle knocks the last one off, and a full train of five goes wild under a rainbow sky.
- **Giant dog**: once a day a huge guardian or working dog wants a tug of war. Pull while it is calm, let go while it growls. Beat it and it joins you.
- **Star dogs**: one dog in twenty arrives with stars around it and keeps them.
- **Outings**: send three dogs on a walk of 1000, 2500 or 5000 real steps. Each outing asks for two types of dog; matching them pays more bones. A fully matched long outing brings a rare dog.
- **Agility**: twelve hurdles with your favourite. 7, 10 or 12 clean jumps win bronze, silver or gold.
- **Daily goals**: three a day, three bones each.
- **Bones**: 2 buy one more try with a dog that is about to leave, 5 lure a rare breed.
- **Travel**: 14 regions, each with the breeds that come from there. New regions open as the pack grows.
- **Breed Book**: every breed with its type and FCI number. Breeds you have not met are shadows.

## Files

| Path | What it is |
| --- | --- |
| `source/` | The game. `Data.mc` is generated. |
| `docs/breeds.csv` | Master list of breeds with FCI number and source |
| `tools/dogs/breeds.txt` | Looks and region of every breed, one line each |
| `tools/dogs/gen_dogs.py` | Draws the 32 frames of every dog into `resources/drawables/dogs/` |
| `tools/world/gen_world.py` | Scenery, icons, fonts, breed data, `drawables.xml` and `Data.mc` |

After editing `breeds.txt`, run both scripts in that order. They need Python 3 with Pillow.

## Build

```
java -Xmx2g -jar <sdk>/bin/monkeybrains.jar -o bin/barkwood.prg -f monkey.jungle -y <developer_key.der> -d fr165 -w
```

The font is Barlow Condensed, under the SIL Open Font License (`tools/fonts/OFL.txt`).
