#!/usr/bin/env python3
"""Build Outpost_ZombieSurvivalTycoon.rbxl with Rojo and publish via Roblox Open Cloud."""

import os
import subprocess
import sys
import urllib.error
import urllib.request

PROJECT_DIR = os.path.dirname(os.path.abspath(__file__))
ENV_FILE = os.path.join(PROJECT_DIR, ".env")
OUTPUT_RBXL = os.path.join(PROJECT_DIR, "Outpost_ZombieSurvivalTycoon.rbxl")


def load_env(path: str) -> None:
    if not os.path.isfile(path):
        return
    with open(path, "r", encoding="utf-8") as fh:
        for raw_line in fh:
            line = raw_line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, val = line.split("=", 1)
            key = key.strip()
            val = val.strip().strip('"').strip("'")
            if key and key not in os.environ:
                os.environ[key] = val


def main() -> int:
    load_env(ENV_FILE)
    api_key = os.environ.get("ROBLOX_API_KEY", "").strip()
    universe_id = os.environ.get("ROBLOX_UNIVERSE_ID", "").strip()
    place_id = os.environ.get("ROBLOX_PLACE_ID", "").strip()

    if not api_key or not universe_id or not place_id:
        print("ERROR: Missing ROBLOX_API_KEY, ROBLOX_UNIVERSE_ID, or ROBLOX_PLACE_ID in .env")
        return 1

    print("[1/2] Building binary place with Rojo...")
    res = subprocess.run(
        ["rojo", "build", "default.project.json", "-o", OUTPUT_RBXL],
        cwd=PROJECT_DIR,
        capture_output=True,
        text=True,
    )
    if res.returncode != 0:
        print("BUILD FAILED:", res.stderr.strip() or res.stdout.strip())
        return 1
    size_kb = os.path.getsize(OUTPUT_RBXL) / 1024.0
    print(f"Build OK: {OUTPUT_RBXL} ({size_kb:.1f} KB)")

    print(f"[2/2] Publishing to Roblox Open Cloud (universe={universe_id}, place={place_id})...")
    with open(OUTPUT_RBXL, "rb") as fh:
        place_data = fh.read()

    url = f"https://apis.roblox.com/universes/v1/{universe_id}/places/{place_id}/versions?versionType=Published"
    req = urllib.request.Request(
        url,
        data=place_data,
        headers={
            "x-api-key": api_key,
            "Content-Type": "application/octet-stream",
        },
        method="POST",
    )

    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            body = resp.read().decode("utf-8", errors="replace")
            print(f"PUBLISH SUCCESS (HTTP {resp.status}): {body}")
            return 0
    except urllib.error.HTTPError as exc:
        err_body = exc.read().decode("utf-8", errors="replace")
        print(f"PUBLISH HTTP ERROR {exc.code}: {err_body}")
        return 1
    except Exception as exc:
        print(f"PUBLISH ERROR: {exc}")
        return 1


if __name__ == "__main__":
    sys.exit(main())
