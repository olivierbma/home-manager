#!/usr/bin/env python3
"""Pin the newest official nightly (or an explicit nightly tag) and asset hashes."""

import argparse
import base64
import json
from pathlib import Path
import urllib.request


def github(path):
    request = urllib.request.Request(
        f"https://api.github.com/repos/pingdotgg/t3code/{path}",
        headers={"Accept": "application/vnd.github+json", "User-Agent": "t3code-nix"},
    )
    with urllib.request.urlopen(request, timeout=60) as response:
        return json.load(response)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tag", help="Pin an explicit v*-nightly.* release")
    args = parser.parse_args()
    if args.tag:
        release = github(f"releases/tags/{args.tag}")
    else:
        releases = github("releases?per_page=100")
        release = next(
            r for r in releases if "-nightly." in r["tag_name"] and not r["draft"]
        )
    tag = release["tag_name"]
    if "-nightly." not in tag:
        raise SystemExit("Expected a nightly release tag")

    assets = {}
    for system, architecture in [("x86_64-linux", "amd64"), ("aarch64-linux", "arm64")]:
        name = f"T3-Code-{tag.removeprefix('v')}-{architecture}.deb"
        asset = next(a for a in release["assets"] if a["name"] == name)
        algorithm, digest = asset["digest"].split(":", 1)
        if algorithm != "sha256" or len(bytes.fromhex(digest)) != 32:
            raise SystemExit(f"Missing SHA256 digest for {name}")
        assets[system] = {
            "name": name,
            "hash": "sha256-" + base64.b64encode(bytes.fromhex(digest)).decode(),
        }

    destination = Path(__file__).with_name("release.json")
    destination.write_text(
        json.dumps({"version": tag.removeprefix("v"), "tag": tag, "assets": assets}, indent=2)
        + "\n"
    )
    print(f"Pinned {tag}. Run nix build .#t3code from the Home Manager root to verify.")


if __name__ == "__main__":
    main()
