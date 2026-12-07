FROM ubuntu:22.04 AS build

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y \
    lib32gcc-s1 \
    lib32stdc++6 \
    lib32z1 \
    ca-certificates \
    wget \
    tar && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /opt/steamcmd

RUN wget https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz && \
    tar -xzf steamcmd_linux.tar.gz

RUN ./steamcmd.sh \
    +force_install_dir /opt/hlds \
    +login anonymous \
    +app_set_config 90 mod cstrike \
    +app_update 90 validate \
    +quit

FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y \
    lib32gcc-s1 \
    lib32stdc++6 \
    lib32z1 \
    ca-certificates && \
    rm -rf /var/lib/apt/lists/*

COPY --from=build /opt/hlds /opt/hlds
COPY data/cstrike/maps/ /opt/hlds/cstrike/maps/

RUN mkdir -p /root/.steam/sdk32 && \
    ln -sf /opt/hlds/steamclient.so /root/.steam/sdk32/steamclient.so

COPY entrypoint.sh /entrypoint.sh
RUN sed -i 's/\r$//' /entrypoint.sh && chmod +x /entrypoint.sh

WORKDIR /opt/hlds

ENV CS_MAP=de_dust2 \
    CS_USER="CS 1.6 Docker Server" \
    CS_PASSWORD="" \
    CS_PORT=27016 \
    SV_LAN=1 \
    CS_ROUNDLIMIT=0

EXPOSE 27016/udp

ENTRYPOINT ["/entrypoint.sh"]
