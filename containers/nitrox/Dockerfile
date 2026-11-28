FROM mcr.microsoft.com/dotnet/runtime:9.0-bookworm-slim@sha256:aa21f09894760dc31b207e29256fcf9a74fb14da4384b81ba49b1f038604087f AS download

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl unzip \
    && rm -rf /var/lib/apt/lists/*

RUN set -eu; \
    case "$(dpkg --print-architecture)" in \
        amd64) arch=x64; checksum=12411e27754831564cd1fc01ced830b4a15bce1a1c3963ffee391050af62113c ;; \
        arm64) arch=arm64; checksum=184cee5292df742d684246a8d7ecd9bb718eeb011190448e4be3f44533bd25b6 ;; \
        *) echo "Unsupported Nitrox architecture" >&2; exit 1 ;; \
    esac; \
    version=1.8.1.0; \
    curl --fail --silent --show-error --location --retry 3 \
        "https://github.com/SubnauticaNitrox/Nitrox/releases/download/${version}/Nitrox_${version}_linux_${arch}.zip" \
        --output /tmp/nitrox.zip; \
    printf '%s  /tmp/nitrox.zip\n' "$checksum" | sha256sum --check; \
    unzip -q /tmp/nitrox.zip -d /opt/nitrox; \
    chmod 0755 /opt/nitrox/Nitrox.Server.Subnautica

FROM mcr.microsoft.com/dotnet/runtime:9.0-bookworm-slim@sha256:aa21f09894760dc31b207e29256fcf9a74fb14da4384b81ba49b1f038604087f

LABEL org.opencontainers.image.title="Subnautica Nitrox Server" \
      org.opencontainers.image.version="1.8.1.0" \
      org.opencontainers.image.url="https://github.com/SubnauticaNitrox/Nitrox/releases/tag/1.8.1.0"

COPY --from=download /opt/nitrox /opt/nitrox
COPY --chmod=0755 entrypoint.sh /usr/local/bin/nitrox-entrypoint
RUN install -d -o 1000 -g 1000 -m 0700 /var/lib/nitrox

ENV HOME=/var/lib/nitrox \
    NITROX_LAUNCHER_PATH=/opt/nitrox \
    NITROX_SAVE="My World" \
    SUBNAUTICA_INSTALLATION_PATH=/mnt/subnautica

USER 1000:1000
WORKDIR /opt/nitrox
EXPOSE 11000/udp

ENTRYPOINT ["/usr/local/bin/nitrox-entrypoint"]
