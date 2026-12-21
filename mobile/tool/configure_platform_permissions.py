from pathlib import Path
import plistlib
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
android_manifest = root / "android/app/src/main/AndroidManifest.xml"
if android_manifest.exists():
    tree = ET.parse(android_manifest)
    manifest = tree.getroot()
    android_ns = "{http://schemas.android.com/apk/res/android}"
    existing = {node.get(android_ns + "name") for node in manifest.findall("uses-permission")}
    for permission in (
        "android.permission.INTERNET",
        "android.permission.ACCESS_NETWORK_STATE",
        "android.permission.CHANGE_WIFI_MULTICAST_STATE",
    ):
        if permission not in existing:
            ET.SubElement(manifest, "uses-permission", {android_ns + "name": permission})
    ET.register_namespace("android", "http://schemas.android.com/apk/res/android")
    tree.write(android_manifest, encoding="utf-8", xml_declaration=True)

ios_plist = root / "ios/Runner/Info.plist"
if ios_plist.exists():
    with ios_plist.open("rb") as handle:
        values = plistlib.load(handle)
    values["NSLocalNetworkUsageDescription"] = (
        "DroidPad uses your local network to discover and connect to your TV receiver."
    )
    values["NSBonjourServices"] = sorted(
        set(values.get("NSBonjourServices", [])) | {"_droidpad._udp."}
    )
    with ios_plist.open("wb") as handle:
        plistlib.dump(values, handle)
print("DroidPad local-network permissions configured where platform projects exist.")
