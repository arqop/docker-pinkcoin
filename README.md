# pinkcoin

The Dockerfiles, Compose sample, and documentation in this repository are MIT licensed (see `LICENSE`). The upstream daemon binaries retain their upstream license; the upstream license text is included at `/usr/share/doc/pinkcoin/upstream-COPYING` in the image and in `licenses/upstream-COPYING` here.

Runtime image for the official pinkcoin daemon using upstream prebuilt binaries. No coin source compilation.

- Source: https://github.com/Pink2Dev/Pink2
- Release: 2.4.0.0
- Image: `ghcr.io/arqop/pinkcoin:v2.4.0.0` (`linux/amd64`)
- Runtime: UID/GID 10001, home `/home/pinkcoin`, data `/home/pinkcoin/.pink2`
- P2P `9134`; The release does not include a CLI binary; process liveness is checked locally. RPC `9135` is not published.

## Run

Copy `compose.yaml` and `pinkcoin.conf.example` to a host directory, rename the example to `pinkcoin.conf`, then run `docker compose up -d`. The config must be readable by UID 10001 and the data directory writable by UID 10001. For a config without secrets, mode 0644 works; otherwise arrange readable ownership and restrictive permissions.

The config explicitly binds P2P to IPv4 `0.0.0.0`. A published port alone does not make a daemon listen on an external interface. The sample does not publish RPC. Pinkcoin 2.4.0.0 uses `pink2d` for both daemon operation and RPC client commands; its release has no separate CLI binary. Its RPC requires `rpcuser` and `rpcpassword`, included as placeholders in the sample config. Replace the password with a long random secret and keep the mounted config readable only by UID 10001 (for example, mode 0600 and host ownership 10001:10001). The healthcheck invokes `pink2d getblockcount` over loopback RPC.

## Publish

The Dockerfile pins and SHA-256 verifies each upstream binary archive (both Unitus binaries are verified separately). Push a version tag such as `v2.4.0.0` to build and publish the version plus `latest` to GHCR. The daemon runs directly as the entrypoint; it uses the matching home and data paths without a wrapper script.
