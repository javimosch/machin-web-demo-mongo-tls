#!/usr/bin/env bash
# Build the demo. Needs machin v0.92.0+ (serve_tls) and a C compiler.
set -e
cd "$(dirname "$0")"
MACHIN="${MACHIN:-machin}"
"$MACHIN" encode framework/bson.src framework/mongo.src framework/machweb.src app.src > app.mfl
"$MACHIN" build app.mfl -o app
echo "built ./app"
