FROM docker:29.0.1-cli AS dockercli

FROM quay.io/nuclio/dashboard:1.13.0-amd64

# Docker Desktop (Engine 29+) is not compatible with the very old Docker CLI shipped in the upstream Nuclio image.
# Replace it with a modern docker client so Nuclio can talk to the local Docker daemon via /var/run/docker.sock.
COPY --from=dockercli /usr/local/bin/docker /usr/local/bin/docker
