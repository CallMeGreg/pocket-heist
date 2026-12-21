"""Validate Godot's generated Apple project before selecting a team in Xcode."""

import argparse
import os
from pathlib import Path
import plistlib
import re
import subprocess


def architectures(lib):
    return set(subprocess.check_output(["xcrun", "lipo", "-archs", lib], text=True).split())


def prepare(channel):
    lab = channel == "playtest"
    name = "PocketHeistLab" if lab else "PocketHeist"
    display = "Heist Lab" if lab else "Pocket Heist"
    bundle = "com.callmegreg.pocketheist" + (".playtest" if lab else "")
    root = Path("build/ios") / channel
    project = root / (name + ".xcodeproj")
    pbx = project / "project.pbxproj"
    settings = pbx.read_text()
    identifiers = re.findall(r'PRODUCT_BUNDLE_IDENTIFIER = "?([^";]+)"?;', settings)
    if set(identifiers) != {bundle} or f'CFBundleDisplayName = "{display}";' not in settings:
        raise SystemExit(f"Unexpected Apple identity in {project}; expected {display} ({bundle})")

    team = os.getenv("APPLE_TEAM_ID", "")
    if team and not re.fullmatch("[A-Z0-9]{10}", team):
        raise SystemExit("APPLE_TEAM_ID must be the ten-character Apple Developer team identifier.")
    pbx.write_text(settings.replace("DEVELOPMENT_TEAM = YOURTEAMID;", f'DEVELOPMENT_TEAM = "{team}";'))

    # Godot emits empty permission prompts even though the game uses none of these APIs.
    plist = root / name / (name + "-Info.plist")
    info = plistlib.loads(plist.read_bytes())
    for key in ("NSCameraUsageDescription", "NSMicrophoneUsageDescription", "NSPhotoLibraryUsageDescription"):
        if info.get(key) == "":
            del info[key]
    plist.write_bytes(plistlib.dumps(info, sort_keys=False))

    # Some 4.8 templates advertise both simulator architectures but ship only x86_64.
    # Merge only a matching simulator build; the device library is never modified.
    lib = root / (name + ".xcframework") / "ios-arm64_x86_64-simulator/libgodot.a"
    arm = Path(os.getenv("GODOT_SIMULATOR_LIB", "build/engine/libgodot.ios.template_release.arm64.simulator.a"))
    if lib.exists() and "arm64" not in architectures(lib):
        if arm.is_file():
            combined = lib.with_suffix(".universal.a")
            subprocess.run(["xcrun", "lipo", "-create", lib, arm, "-output", combined], check=True)
            if not {"arm64", "x86_64"} <= architectures(combined):
                raise SystemExit(f"Missing simulator architecture in {combined}")
            combined.replace(lib)
        else:
            print("Apple Silicon simulator slice missing. Use a physical device or set GODOT_SIMULATOR_LIB.")
    print(f"{display} ({bundle}): open {project}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("channel", choices=("playtest", "production"))
    prepare(parser.parse_args().channel)
