#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCKERFILE_PATH="${SCRIPT_DIR}/docker/docker.esp32"
DEFAULT_MOUNT_TARGET="/workspace"

usage() {
	cat <<'EOF'
Usage:
  ./run.sh build <tag>
  ./run.sh run <tag> <host-folder>

Commands:
  build   Ensure the image exists locally, otherwise pull it from GHCR or build it with podman.
  run     Run an existing local image and mount <host-folder> into the container.
EOF
}

require_podman() {
	if ! command -v podman >/dev/null 2>&1; then
		echo "Error: podman is required but was not found in PATH." >&2
		exit 1
	fi
}

local_image_exists() {
	local image="$1"
	podman image exists "$image"
}

build_image() {
	local tag="ghcr.io/quanghainguyen/$1"

	if local_image_exists "$tag"; then
		echo "Image already exists locally: $tag"
		return 0
	fi

	echo "Local image not found. Attempting to pull $tag"
	if podman pull "$tag"; then
		echo "Pulled image successfully: $tag"
		return 0
	fi

	echo "Image not found in GHCR. Building locally: $tag"
	podman build \
		--tag "$tag" \
		--file "$DOCKERFILE_PATH" \
		"$SCRIPT_DIR"
}

run_image() {
	local tag="$1"
	local host_dir="$2"
	local resolved_host_dir


	if ! local_image_exists "$tag"; then
		echo "Image does not exist locally: $tag" >&2
		echo "Use './run.sh build $tag' first." >&2
		exit 1
	fi

	if [[ ! -d "$host_dir" ]]; then
		echo "Error: mount folder does not exist: $host_dir" >&2
		exit 1
	fi

	resolved_host_dir="$(realpath "$host_dir")"

    
    podman run --rm -it \
        --name zephyr-espressif \
        -p 0.0.0.0:8800:8800 \
        -p 0.0.0.0:2222:22 \
        -p 0.0.0.0:3333:3333 \
        --volume "${resolved_host_dir}:${DEFAULT_MOUNT_TARGET}:Z" \
        -w "${DEFAULT_MOUNT_TARGET}" \
        "$tag"
}

main() {
	local command="${1:-}"
	local tag="${2:-}"

	if [[ -z "$command" || -z "$tag" ]]; then
		usage >&2
		exit 1
	fi

	require_podman

	case "$command" in
		build)
			if [[ $# -ne 2 ]]; then
				usage >&2
				exit 1
			fi
			build_image "$tag"
			;;
		run)
			if [[ $# -ne 3 ]]; then
				usage >&2
				exit 1
			fi
			run_image "$tag" "$3"
			;;
		*)
			echo "Error: unsupported command '$command'" >&2
			usage >&2
			exit 1
			;;
	esac
}

main "$@"
