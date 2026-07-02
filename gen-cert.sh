#!/usr/bin/env bash
# Generate a throwaway self-signed cert+key for local testing. Never commit
# these — regenerate them yourself (that's the point of this script).
set -e
openssl req -x509 -newkey rsa:2048 -nodes \
  -keyout server.key -out server.crt -days 1 -subj "/CN=localhost"
echo "generated server.crt / server.key (self-signed, 1 day)"
