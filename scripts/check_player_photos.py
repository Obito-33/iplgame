#!/usr/bin/env python3
"""Check remote player portrait URLs without making missing portraits fatal to builds."""
import concurrent.futures
import json
import urllib.error
import urllib.request
from pathlib import Path

DATA = Path("data/ipl_2027_squads.json")
TIMEOUT = 12
MAX_WORKERS = 10

def check(item):
    name, url = item
    request = urllib.request.Request(
        url,
        headers={"User-Agent": "JESUS-TYSON-IPL-2027-photo-check/1.0", "Range": "bytes=0-31"},
        method="GET",
    )
    try:
        with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
            code = response.status
            content_type = response.headers.get("Content-Type", "").lower()
            signature = response.read(32)
        valid_signature = (
            signature.startswith(bytes([255, 216, 255]))
            or signature.startswith(bytes([137, 80, 78, 71, 13, 10, 26, 10]))
            or (len(signature) >= 12 and signature[:4] == b"RIFF" and signature[8:12] == b"WEBP")
        )
        if code in (200, 206):
            if "image/" in content_type or valid_signature:
                return name, True, f"HTTP {code} {content_type or 'image signature'}"
            return name, False, f"HTTP {code}, non-image response ({content_type or 'unknown type'})"
        return name, False, f"HTTP {code}"
    except (urllib.error.URLError, TimeoutError, OSError) as exc:
        return name, False, str(exc).splitlines()[0][:180]

def main():
    payload = json.loads(DATA.read_text(encoding="utf-8"))
    items = []
    for team in payload.get("teams", []):
        for player in team.get("players", []):
            url = player.get("photo_url", "")
            if isinstance(url, str) and url.startswith("https://"):
                items.append((player.get("name", "Unknown"), url))

    print(f"Checking {len(items)} remote player photo URLs...")
    with concurrent.futures.ThreadPoolExecutor(max_workers=MAX_WORKERS) as pool:
        results = list(pool.map(check, items))

    good = [r for r in results if r[1]]
    bad = [r for r in results if not r[1]]
    print(f"PHOTO URL CHECK: {len(good)}/{len(items)} reachable image responses")
    for name, _, detail in bad:
        print(f"WARNING: {name}: {detail}")
    if not items:
        print("No remote player photo URLs found.")
    # Diagnostic only: external image hosts can rate-limit CI or block automated requests.
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
