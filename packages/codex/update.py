#!/usr/bin/env python3
"""Pin the latest stable Codex binary release, or a specific stable release tag."""

import argparse
import base64
import json
from pathlib import Path
import re
import urllib.parse
import urllib.request


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tag", help="Pin an explicit rust-vX.Y.Z release")
    args = parser.parse_args()
    if args.tag and not re.fullmatch(r"rust-v\d+\.\d+\.\d+", args.tag):
        parser.error("--tag must have the form rust-vX.Y.Z")
    endpoint = (
        "releases/tags/" + urllib.parse.quote(args.tag, safe="")
        if args.tag
        else "releases/latest"
    )
    request = urllib.request.Request(
        f"https://api.github.com/repos/openai/codex/{endpoint}",
        headers={"Accept": "application/vnd.github+json", "User-Agent": "codex-nix"},
    )
    with urllib.request.urlopen(request, timeout=60) as response:
        release = json.load(response)
    tag = release["tag_name"]
    if (
        release["draft"]
        or release["prerelease"]
        or not re.fullmatch(r"rust-v\d+\.\d+\.\d+", tag)
    ):
        raise SystemExit("Expected a stable rust-vX.Y.Z release")

    assets_by_name = {asset["name"]: asset for asset in release["assets"]}
    assets = {}
    for system, target in [
        ("x86_64-linux", "x86_64-unknown-linux-musl"),
        ("aarch64-linux", "aarch64-unknown-linux-musl"),
    ]:
        name = f"codex-package-{target}.tar.gz"
        asset = assets_by_name.get(name)
        digest = (asset or {}).get("digest") or ""
        if not re.fullmatch(r"sha256:[0-9a-f]{64}", digest):
            raise SystemExit(f"Missing release asset or SHA256 digest: {name}")
        assets[system] = {
            "name": name,
            "hash": "sha256-" + base64.b64encode(bytes.fromhex(digest[7:])).decode(),
        }

    destination = Path(__file__).with_name("release.json")
    destination.write_text(
        json.dumps(
            {"version": tag.removeprefix("rust-v"), "tag": tag, "assets": assets},
            indent=2,
        )
        + "\n"
    )
    print(f"Pinned {tag}. Run nix build .#codex from the Home Manager root to verify.")


if __name__ == "__main__":
    main()
