#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

forge script script/DemoBroadcast.s.sol:DemoBroadcast \
    --sig "${1:-run}()" \
    --rpc-url http://127.0.0.1:8546 \
    --broadcast --slow
