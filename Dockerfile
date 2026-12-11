# syntax=docker/dockerfile:1
# Reproducible Caddy build with two modules compiled in:
#   dns.providers.rfc2136  -> ACME DNS-01 via RFC 2136 dynamic updates (TSIG)
#   events.handlers.exec   -> shell command on certificate events
#
# Every version is a pin (no floating main). Renovate bumps them through pull
# requests, which merge once the required checks are green.
ARG CADDY_VERSION=2.11.9
ARG RFC2136_VERSION=e50b9f25dd68882c76758446195aca0507be3c05
ARG EVENTSEXEC_VERSION=3a351bf9c023b8f9305aaceaa5bf004b31a0ca3d
# CVE-2026-78661 (golang.org/x/net/html DoS): Caddy 2.11.9 pulls v0.60.0, the
# fix is v0.62.0. `--replace` raises the version in the build's go.mod without
# patching Caddy itself. Renovate keeps this pin current.
ARG XNET_VERSION=v0.65.0
ARG BASE_DIGEST=unknown

FROM caddy:${CADDY_VERSION}-builder AS builder
ARG RFC2136_VERSION
ARG EVENTSEXEC_VERSION
ARG XNET_VERSION
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    xcaddy build \
      --with github.com/caddy-dns/rfc2136@${RFC2136_VERSION} \
      --with github.com/mholt/caddy-events-exec@${EVENTSEXEC_VERSION} \
      --replace golang.org/x/net=golang.org/x/net@${XNET_VERSION}

FROM caddy:${CADDY_VERSION}-alpine
ARG CADDY_VERSION
ARG RFC2136_VERSION
ARG EVENTSEXEC_VERSION
ARG XNET_VERSION
ARG BASE_DIGEST
# The base tag is frozen: upstream does not rebuild caddy:<version>-alpine when
# Alpine publishes security fixes. Without this step, busybox/openssl CVEs stay
# in the image until Caddy cuts a new release.
RUN apk upgrade --no-cache
COPY --from=builder /usr/bin/caddy /usr/bin/caddy
LABEL org.opencontainers.image.source="https://github.com/lenucksi/caddy-rfc2136" \
      org.opencontainers.image.description="Prebuilt Caddy with the RFC 2136 DNS-01 provider and the events-exec handler" \
      org.opencontainers.image.version="${CADDY_VERSION}" \
      org.opencontainers.image.base.digest="${BASE_DIGEST}" \
      org.opencontainers.image.rfc2136.version="${RFC2136_VERSION}" \
      org.opencontainers.image.events-exec.version="${EVENTSEXEC_VERSION}"
