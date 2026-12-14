#!/usr/bin/env bash
cd "$(dirname "$0")"
set -a
source .env
set +a
litellm --config config.yaml --port 4000
