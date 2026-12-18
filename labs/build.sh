#!/usr/bin/env bash
set -euo pipefail

echo "Stage 1: Build"
python3 -m py_compile app.py

echo "Stage 2: Test"
python3 -m unittest -v

echo "Stage 3: Package"
mkdir -p artifacts
tar -czf artifacts/app.tar.gz app.py

echo "Build successful: artifacts/app.tar.gz"
