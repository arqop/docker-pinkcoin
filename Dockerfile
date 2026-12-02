FROM debian:trixie-slim AS fetch
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl tar xz-utils && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp/dist
RUN curl -fSL https://github.com/Pink2Dev/Pink2/releases/download/2.4.0.0/Pinkcoin-Linux-2.4.0.0.tar.xz -o archive.tar.xz && echo "da8741e2bcf49309f1e2fb5183698ea8baae7c4d3dbaf72410759d0c11d3b62b  archive.tar.xz" | sha256sum -c - && mkdir -p /out /tmp/bin && tar -xf archive.tar.xz -C /out && install -m 0755 $(find /out -type f -name pink2d | head -n1) /tmp/bin/pink2d

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl libstdc++6 xz-utils && rm -rf /var/lib/apt/lists/*
RUN groupadd --gid 10001 pinkcoin && useradd --uid 10001 --gid 10001 --create-home --home-dir /home/pinkcoin --shell /usr/sbin/nologin pinkcoin && mkdir -p /home/pinkcoin/.pink2 && chown -R 10001:10001 /home/pinkcoin
COPY --from=fetch /tmp/bin/pink2d /usr/local/bin/pink2d
COPY licenses/upstream-COPYING /usr/share/doc/pinkcoin/upstream-COPYING
ENV HOME=/home/pinkcoin
WORKDIR /home/pinkcoin
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
USER 10001:10001
VOLUME ["/home/pinkcoin/.pink2"]
EXPOSE 9134
HEALTHCHECK --interval=5m --timeout=10s --start-period=2m --retries=3 CMD pink2d -datadir=/home/pinkcoin/.pink2 getblockcount >/dev/null || exit 1
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["-datadir=/home/pinkcoin/.pink2", "-conf=/home/pinkcoin/.pink2/pinkcoin.conf", "-printtoconsole"]
