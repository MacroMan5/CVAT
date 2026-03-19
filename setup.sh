#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"

echo "============================================"
echo "    CVAT + Nuclio - One-Click Setup"
echo "============================================"
echo

# Check Docker
if ! docker info &>/dev/null; then
    echo "[!] Docker is not running. Please start Docker first."
    exit 1
fi

# Clone CVAT if not present
if [ ! -d "$ROOT/cvat" ]; then
    echo "[1/3] Cloning official CVAT repository..."
    git clone https://github.com/cvat-ai/cvat.git "$ROOT/cvat"
    echo "      OK!"
    echo
else
    echo "[1/3] CVAT already cloned, skipping."
    echo
fi

# Copy overlay files
echo "[2/3] Applying overlay configuration..."
cp "$ROOT/overlay/docker-compose.override.yml" "$ROOT/cvat/docker-compose.override.yml"
mkdir -p "$ROOT/cvat/dockerfiles"
cp "$ROOT/overlay/dockerfiles/nuclio-dashboard.Dockerfile" "$ROOT/cvat/dockerfiles/nuclio-dashboard.Dockerfile"
echo "      OK!"
echo

# Build Nuclio image
echo "[3/3] Building custom Nuclio image..."
cd "$ROOT/cvat"
docker compose build nuclio
echo "      OK!"
echo

echo "============================================"
echo "  Setup complete!"
echo
echo "  Run ./launch-cvat.sh to start CVAT."
echo "  CVAT will be at http://localhost:8080"
echo "  Nuclio dashboard at http://localhost:8070"
echo "============================================"
