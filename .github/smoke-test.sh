#!/usr/bin/env bash
# Boot an image with no network, no Ring token and no saved state, and check
# that the pieces it is built from work. It never contacts Ring.
set -euo pipefail

image=${1:?usage: smoke-test.sh <image>}
name="ring-mqtt-smoke-$$"
docker=${DOCKER:-docker}

trap '$docker rm -f "$name" >/dev/null 2>&1 || true' EXIT
$docker create --name "$name" --network none "$image" >/dev/null
$docker cp "$(dirname "$0")/../config.json" "$name:/data/config.json" >/dev/null
$docker start "$name" >/dev/null

for _ in $(seq 60); do
    if $docker exec "$name" curl -fsS -o /dev/null http://127.0.0.1:55123/ 2>/dev/null; then
        up=1
        break
    fi
    sleep 1
done
if [ -z "${up:-}" ]; then
    $docker logs "$name"
    echo "FAIL: the web UI did not answer within 60 seconds"
    exit 1
fi
echo "ok: the web UI answers without a Ring token"

$docker exec "$name" /app/ring-mqtt/ringstream/ringstream -h >/dev/null 2>&1
echo "ok: the stream helper runs"

$docker exec -w /app/ring-mqtt "$name" node --input-type=module -e '
    import { execFileSync } from "child_process"
    import ffmpeg from "ffmpeg-for-homebridge"
    console.log("ok: " + execFileSync(ffmpeg, ["-version"]).toString().split("\n")[0])'
