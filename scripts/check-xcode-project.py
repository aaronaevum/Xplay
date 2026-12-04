#!/usr/bin/env python3
"""Sanity-check the hand-written Xcode project.

- Parses project.pbxproj and verifies every referenced source/resource
  file (PBXFileReference with sourceTree "<group>") exists on disk,
  resolving paths through the PBXGroup hierarchy.
- Verifies a shared scheme named after the target exists and its
  BlueprintName / BuildableName match the project target.
- Parses Info.plist with plistlib and JSON-loads every Contents.json.

Prints a PASS/FAIL summary and exits non-zero on any failure.
"""
import json
import os
import plistlib
import re
import sys
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PBXPROJ = os.path.join(ROOT, "OpenXPlayCompanion.xcodeproj", "project.pbxproj")
SCHEME = os.path.join(
    ROOT, "OpenXPlayCompanion.xcodeproj", "xcshareddata",
    "xcschemes", "OpenXPlayCompanion.xcscheme",
)
TARGET_NAME = "OpenXPlayCompanion"

failures = []
notes = []


def fail(msg):
    failures.append(msg)


def parse_pbxproj(text):
    """Return {object_id: {isa, path, name, children, ...}} for the
    PBXFileReference and PBXGroup objects we care about."""
    objects = {}
    # Split object definitions: ID /* comment */ = { ... };
    pattern = re.compile(
        r"([0-9A-F]{24})(?:\s*/\*[^*]*\*/)?\s*=\s*\{(.*?)\};", re.S
    )
    for obj_id, body in pattern.findall(text):
        isa = re.search(r"isa\s*=\s*(\w+);", body)
        if not isa or isa.group(1) not in ("PBXFileReference", "PBXGroup"):
            continue
        entry = {"isa": isa.group(1)}
        for key in ("path", "name"):
            m = re.search(rf"\b{key}\s*=\s*(?:\"([^\"]*)\"|([^;\s]+));", body)
            if m:
                entry[key] = m.group(1) or m.group(2)
        st = re.search(r"sourceTree\s*=\s*(?:\"([^\"]*)\"|([^;\s]+));", body)
        if st:
            entry["sourceTree"] = st.group(1) or st.group(2)
        children = re.search(r"children\s*=\s*\((.*?)\);", body, re.S)
        if children:
            entry["children"] = re.findall(r"([0-9A-F]{24})", children.group(1))
        objects[obj_id] = entry
    return objects


def main():
    if not os.path.isfile(PBXPROJ):
        fail(f"missing project.pbxproj at {PBXPROJ}")
        report()
        return 1
    text = open(PBXPROJ, encoding="utf-8").read()
    objects = parse_pbxproj(text)

    # Build child -> parent map from groups.
    parent = {}
    for obj_id, entry in objects.items():
        if entry["isa"] == "PBXGroup":
            for child in entry.get("children", []):
                parent[child] = obj_id

    def resolve(obj_id):
        parts = []
        cur = obj_id
        seen = set()
        while cur in objects and cur not in seen:
            seen.add(cur)
            entry = objects[cur]
            if entry.get("path"):
                parts.append(entry["path"])
            cur = parent.get(cur)
        parts.reverse()
        return os.path.join(ROOT, *parts) if parts else ROOT

    checked = 0
    for obj_id, entry in objects.items():
        if entry["isa"] != "PBXFileReference":
            continue
        if entry.get("sourceTree") != "<group>":
            notes.append(f"skip (sourceTree={entry.get('sourceTree')}): {entry.get('path')}")
            continue
        full = resolve(obj_id)
        checked += 1
        if os.path.exists(full):
            notes.append(f"ok: {os.path.relpath(full, ROOT)}")
        else:
            fail(f"referenced file missing on disk: {os.path.relpath(full, ROOT)}")
    if checked == 0:
        fail("no PBXFileReference files were checked")

    # Sources build phase must list at least one Swift file.
    swift_refs = [e for e in objects.values()
                  if e["isa"] == "PBXFileReference"
                  and (e.get("path") or "").endswith(".swift")]
    if len(swift_refs) < 5:
        fail(f"expected >=5 Swift files referenced, found {len(swift_refs)}")

    # Scheme check.
    if not os.path.isfile(SCHEME):
        fail(f"missing shared scheme: {os.path.relpath(SCHEME, ROOT)}")
    else:
        tree = ET.parse(SCHEME)
        refs = tree.getroot().iter("BuildableReference")
        names = {(r.get("BlueprintName"), r.get("BuildableName")) for r in refs}
        if (TARGET_NAME, f"{TARGET_NAME}.app") not in names:
            fail(f"scheme BlueprintName/BuildableName mismatch: {names}")
        else:
            notes.append(f"ok: scheme {TARGET_NAME}.xcscheme matches target")

    # Target / bundle settings present in pbxproj.
    for needle in (
        "PRODUCT_BUNDLE_IDENTIFIER = cc.aaronlx.openxplaycompanion;",
        "IPHONEOS_DEPLOYMENT_TARGET = 16.0;",
        "INFOPLIST_FILE = OpenXPlayCompanion/Info.plist;",
        "GENERATE_INFOPLIST_FILE = NO;",
        "MARKETING_VERSION = 0.2.1;",
    ):
        if needle not in text:
            fail(f"missing build setting in pbxproj: {needle}")

    # Info.plist parses and carries the required keys.
    info_path = os.path.join(ROOT, "OpenXPlayCompanion", "Info.plist")
    try:
        with open(info_path, "rb") as f:
            info = plistlib.load(f)
        for key in ("NSLocalNetworkUsageDescription", "UILaunchStoryboardName"):
            if key not in info:
                fail(f"Info.plist missing key: {key}")
        ats = info.get("NSAppTransportSecurity", {})
        if ats.get("NSAllowsLocalNetworking") is not True:
            fail("Info.plist NSAppTransportSecurity.NSAllowsLocalNetworking != true")
        if info.get("UILaunchStoryboardName") != "LaunchScreen":
            fail("Info.plist UILaunchStoryboardName != LaunchScreen")
        if info.get("CFBundleShortVersionString") != "$(MARKETING_VERSION)":
            fail("Info.plist CFBundleShortVersionString must be $(MARKETING_VERSION), not a hard-coded version")
        if info.get("CFBundleVersion") != "$(CURRENT_PROJECT_VERSION)":
            fail("Info.plist CFBundleVersion must be $(CURRENT_PROJECT_VERSION), not a hard-coded build number")
        notes.append("ok: Info.plist parses, required keys present")
    except Exception as e:  # noqa: BLE001
        fail(f"Info.plist failed to parse: {e}")

    # LaunchScreen storyboard exists (UILaunchStoryboardName target).
    ls = os.path.join(ROOT, "OpenXPlayCompanion", "LaunchScreen.storyboard")
    if not os.path.isfile(ls):
        fail("LaunchScreen.storyboard missing")
    else:
        try:
            ET.parse(ls)
            notes.append("ok: LaunchScreen.storyboard is well-formed XML")
        except Exception as e:  # noqa: BLE001
            fail(f"LaunchScreen.storyboard XML parse failed: {e}")

    # Every Contents.json loads as JSON.
    for dirpath, _dirs, files in os.walk(os.path.join(ROOT, "OpenXPlayCompanion")):
        for name in files:
            if name == "Contents.json":
                p = os.path.join(dirpath, name)
                try:
                    json.load(open(p, encoding="utf-8"))
                    notes.append(f"ok: {os.path.relpath(p, ROOT)}")
                except Exception as e:  # noqa: BLE001
                    fail(f"Contents.json failed to parse ({p}): {e}")

    # App icon file exists and is a PNG.
    icon = os.path.join(
        ROOT, "OpenXPlayCompanion", "Assets.xcassets",
        "AppIcon.appiconset", "AppIcon-1024.png")
    if not os.path.isfile(icon):
        fail("AppIcon-1024.png missing (run scripts/generate-icon.py)")
    else:
        with open(icon, "rb") as f:
            if f.read(8) != b"\x89PNG\r\n\x1a\n":
                fail("AppIcon-1024.png is not a PNG")
            else:
                notes.append("ok: AppIcon-1024.png present and is a PNG")

    report()
    return 0 if not failures else 1


def report():
    for n in notes:
        print(n)
    if failures:
        print("\nFAIL:")
        for f_ in failures:
            print(f"  - {f_}")
        print(f"RESULT: FAIL ({len(failures)} problem(s))")
    else:
        print("\nRESULT: PASS (all referenced files exist, scheme matches, plists/JSON valid)")


if __name__ == "__main__":
    sys.exit(main())
