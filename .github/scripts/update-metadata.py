#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

## @file update-metadata.py
## @brief Script to update program metadata.json version and changelog.

import argparse
import json
import os
import sys
from datetime import datetime

def update_metadata(module_dir, new_version):
    file_path = os.path.join(module_dir, "metadata.json")
    if not os.path.exists(file_path):
        print(f"::error::Metadata file not found: {file_path}", file=sys.stderr)
        sys.exit(1)

    with open(file_path, "r", encoding="utf-8") as f:
        data = json.load(f)

    current_version = data.get("package", {}).get("version")
    release = "1"
    full_version = f"{new_version}-{release}"

    if new_version == current_version:
        print(f"Version {current_version} is already up to date.")
        return

    print(f"New version detected: {new_version}")

    changelog = data.get("changelog", [])
    if any(entry[2] == full_version for entry in changelog if len(entry) > 2):
        print(f"Version {full_version} already exists in changelog. Skipping.")
        return

    date_str = datetime.now().strftime("%Y%m%d")
    changelog.insert(0, [date_str, "ekaaty", full_version])

    data["package"]["version"] = new_version
    data["changelog"] = changelog

    with open(file_path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")

    print(f"Successfully updated metadata for {module_dir}.")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Update metadata.json with new SPED version.")
    parser.add_argument("module", help="Target module directory")
    parser.add_argument("version", help="New version string")
    args = parser.parse_args()

    update_metadata(args.module, args.version)
