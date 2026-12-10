FROM debian:trixie-slim AS hiperc-smoke

RUN apt-get update \
    && apt-get install -y --no-install-recommends ghostscript printer-driver-foo2zjs \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/hiperc-smoke
COPY tests/hiperc-smoke.sh tests/test-page.ps ./
USER 65534:65534
ENTRYPOINT ["/bin/sh", "/opt/hiperc-smoke/hiperc-smoke.sh"]

FROM debian:trixie-slim AS bridge

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        avahi-daemon cups cups-client cups-filters cups-filters-core-drivers \
        dbus ghostscript printer-driver-foo2zjs xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && ln -sf ../backend-available/socket /usr/lib/cups/backend/socket

COPY server/ /opt/oki/
RUN /bin/sh /opt/oki/install-ppd.sh
EXPOSE 631/tcp
ENTRYPOINT ["/bin/sh", "/opt/oki/start.sh"]

FROM bridge AS integration
RUN apt-get update \
    && apt-get install -y --no-install-recommends avahi-utils cups-ipp-utils python3-minimal \
    && rm -rf /var/lib/apt/lists/*
COPY tests/ /opt/oki-tests/

FROM bridge AS production
