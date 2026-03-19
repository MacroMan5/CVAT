#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"

# Check setup
if [ ! -f "$ROOT/cvat/docker-compose.override.yml" ]; then
    echo "[!] CVAT not set up yet. Run ./setup.sh first."
    exit 1
fi

cd "$ROOT/cvat"

# Check Docker
if ! docker info &>/dev/null; then
    echo "[!] Docker is not running. Please start Docker first."
    exit 1
fi

# Build Nuclio image if missing
if ! docker image inspect cvat/nuclio-dashboard:1.13.0-docker29 &>/dev/null; then
    echo "[1/4] Building Nuclio image (first launch)..."
    docker compose build nuclio
    echo "      OK!"
    echo
fi

# Start CVAT
echo "[2/4] Starting CVAT containers..."
docker compose up -d
echo "      OK!"
echo

# Wait for CVAT to be ready
echo "[3/4] Waiting for CVAT to be ready..."
until curl -sf http://localhost:8080/api/server/about &>/dev/null; do
    sleep 2
done
echo "      CVAT is ready!"
echo

# Open browser
echo "[4/4] Opening browser..."
if command -v xdg-open &>/dev/null; then
    xdg-open "http://localhost:8080"
elif command -v open &>/dev/null; then
    open "http://localhost:8080"
fi

echo "============================================"
echo "  CVAT is running on http://localhost:8080"
echo "  Nuclio dashboard on http://localhost:8070"
echo "  Press Ctrl+C to stop."
echo "============================================"

# Trap Ctrl+C to gracefully stop
trap 'echo; echo "Stopping CVAT..."; docker compose down; echo "Done!"' INT TERM
wait
