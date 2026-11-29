# Regenerates the per-device launcher icon resources from the 54 x 54 master.
# Each device folder is picked up by the SDK default.jungle resource path
# (resources-<device>). Sizes are the exact launcher icon sizes requested by
# the device definitions in Connect IQ SDK 9.3.
#
# Usage: python -I tools/make-device-icons.py
from PIL import Image
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "resources", "drawables", "launcher_icon.png")

KNOWN = {
    "approachs7243mm": (60, 60),
    "approachs7247mm": (65, 65),
    "d2mach1": (60, 60),
    "d2mach2": (65, 65),
    "d2mach2pro": (65, 65),
    "enduro3": (40, 40),
    "enduro4": (40, 40),
    "epix2": (60, 60),
    "epix2pro42mm": (60, 60),
    "epix2pro47mm": (60, 60),
    "epix2pro51mm": (60, 60),
    "fenix7": (40, 40),
    "fenix7pro": (40, 40),
    "fenix7pronowifi": (40, 40),
    "fenix7s": (40, 40),
    "fenix7spro": (40, 40),
    "fenix7x": (40, 40),
    "fenix7xpro": (40, 40),
    "fenix7xpronowifi": (40, 40),
    "fenix843mm": (60, 60),
    "fenix847mm": (65, 65),
    "fenix8pro47mm": (65, 65),
    "fenix8solar47mm": (40, 40),
    "fenix8solar51mm": (40, 40),
    "fenix943mm": (60, 60),
    "fenix947mm": (65, 65),
    "fenix9pro43mm": (60, 60),
    "fenix9pro47mm": (65, 65),
    "fenix9pro51mm": (65, 65),
    "fenix9prosolar47mm": (40, 40),
    "fenix9prosolar51mm": (40, 40),
    "fenixe": (60, 60),
    "fr165": (54, 54),
    "fr165m": (54, 54),
    "fr170": (54, 54),
    "fr170m": (54, 54),
    "fr255": (40, 40),
    "fr255m": (40, 40),
    "fr255s": (40, 40),
    "fr255sm": (40, 40),
    "fr265": (60, 60),
    "fr265s": (60, 60),
    "fr57042mm": (54, 54),
    "fr57047mm": (65, 65),
    "fr70": (54, 54),
    "fr955": (40, 40),
    "fr965": (65, 65),
    "fr970": (65, 65),
    "instinct3amoled45mm": (60, 60),
    "instinct3amoled50mm": (60, 60),
    "instinctcrossoveramoled": (38, 38),
    "marq2": (60, 60),
    "marq2aviator": (60, 60),
    "marq3": (65, 65),
    "venu3": (70, 70),
    "venu3s": (70, 70),
    "venu441mm": (54, 54),
    "venu445mm": (65, 65),
    "vivoactive5": (56, 56),
    "vivoactive6": (54, 54),
}


def main():
    src = Image.open(SRC).convert("RGBA")
    for device, size in KNOWN.items():
        out = os.path.join(ROOT, "resources-" + device, "drawables")
        os.makedirs(out, exist_ok=True)
        if size == src.size:
            icon = src
        else:
            icon = src.resize(size, Image.NEAREST)
        icon.save(os.path.join(out, "launcher_icon.png"))
        with open(os.path.join(out, "drawables.xml"), "w", newline="\n") as f:
            f.write('<drawables>\n')
            f.write('    <bitmap id="LauncherIcon" filename="launcher_icon.png"/>\n')
            f.write('</drawables>\n')
    print(f"regenerated {len(KNOWN)} device icon sets")


if __name__ == "__main__":
    main()
