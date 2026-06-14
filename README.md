# ESP32 Zephyr Workspace

This repository provides a Podman-based development container for Zephyr on Espressif targets such as ESP32, ESP32-S2, and ESP32-S3. The image bundles a pinned Zephyr checkout, the minimal Zephyr SDK toolchains for Espressif targets, `west`, `code-server`, and a small VS Code workspace configuration.

## What this repository contains

- `start.sh`: helper script to build or run the container image.
- `docker/docker.esp32`: container definition for the Zephyr + Espressif toolchain environment.
- `scripts/entrypoint.sh`: container entrypoint that starts `sshd` and `code-server`.
- `scripts/zephyr.code-workspace`: the workspace opened by `code-server` inside the container.
- `scripts/espressif/west.yml`: reduced west manifest for Espressif-focused Zephyr development.

## Requirements

- Linux with `podman` available in `PATH`
- Network access for the first image pull or build
- A host folder to mount into the container as `/workspace`

## Quick start

Build or pull the image:

```bash
./start.sh build esp32-zephyr:v0.0.9
```

The build helper first looks for a local image named `ghcr.io/quanghainguyen/esp32-zephyr:v0.0.9`, then tries to pull it from GHCR, and finally builds it locally from `docker/docker.esp32` if needed.

Run the container and mount your Zephyr application workspace:

```bash
./start.sh run ghcr.io/quanghainguyen/esp32-zephyr:v0.0.9 ~/workspace/zephyrproject
```

The mounted host directory is available in the container at `/workspace` and becomes the working directory for the session.

## Exposed services

When the container starts, it publishes these ports:

- `8800`: `code-server`
- `2222`: SSH
- `3333`: additional debug port mapping

Open `http://localhost:8800` in a browser to use the in-container editor.

For SSH access:

- Host: `localhost`
- Port: `2222`
- User: `root`
- Password: `zephyr`

## Container layout

- `/workspace`: your mounted project directory
- `/opt/toolchains/zephyr`: pinned Zephyr source tree
- `/opt/toolchains/modules`: west-managed Zephyr modules
- `/opt/toolchains/zephyr-sdk-0.16.8`: installed Zephyr SDK

Interactive shell sessions automatically source:

- the Python virtual environment at `/opt/venv`
- Zephyr environment setup from `/opt/toolchains/zephyr/zephyr-env.sh`

## Toolchain details

The image currently pins:

- Zephyr to commit `26603cefaf41298c417f2eee834ed40d9ab35d3a`
- Zephyr SDK to `0.16.8`
- `code-server` to `4.93.1`

The installed Zephyr SDK toolchains target:

- `xtensa-espressif_esp32_zephyr-elf`
- `xtensa-espressif_esp32s2_zephyr-elf`
- `xtensa-espressif_esp32s3_zephyr-elf`

## Notes

- `start.sh build <tag>` stores or pulls the image as `ghcr.io/quanghainguyen/<tag>`.
- `start.sh run <tag> <host-folder>` expects the exact local image name. If you used the build command above, pass the fully qualified image name to `run`.
- The workspace opened by `code-server` includes `/workspace` plus the Zephyr source and module directories for navigation.

## Reference

This repo is based on the docker file from: [introduction-to-zephyr](https://github.com/ShawnHymel/introduction-to-zephyr)