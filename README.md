# caddy-rfc2136

Prebuilt Caddy with an RFC 2136 DNS-01 provider and an event handler that runs
on certificate events — for any DNS server that accepts dynamic updates.

Two modules are compiled in:

- `github.com/caddy-dns/rfc2136` (`dns.providers.rfc2136`) — ACME DNS-01 via
  RFC 2136 dynamic updates, TSIG supported
- `github.com/mholt/caddy-events-exec` (`events.handlers.exec`) — shell command
  on certificate events, e.g. reload a service after a renewal

## Tags

- `:2.11.9` — exact version (pins live in the `Dockerfile`)
- `:2` — major alias that follows upstream Caddy's `:2`

## Update policy

- **Renovate** bumps the pins (`CADDY_VERSION`, module commits, action SHAs) and
  merges minor/patch/digest PRs automatically once `verify` is green. Module
  commit pins and majors stay manual.
- **Daily**, the workflow rebuilds and publishes when the upstream base image
  digest changes.
- **Mondays** it rebuilds unconditionally. The pinned `caddy:<version>-alpine`
  base tag is frozen upstream, so `apk upgrade` in the `Dockerfile` is what
  carries Alpine's security fixes into the image.
- Vulnerability scans run weekly against the published image and report to
  GitHub code scanning. They do not gate merges.

## Signature

After pushing, the workflow signs by digest with a key-based cosign key (GitHub
secrets `COSIGN_PRIVATE_KEY` / `COSIGN_PASSWORD`) in the legacy `.sig` format,
so `containers/image` policies can verify it at pull time. The matching public
key is [`cosign.pub`](cosign.pub).

A SLSA provenance attestation is produced as well (`actions/attest`) — public
evidence, not a replacement for the pull-time signature.

## Verifying the image

`/etc/containers/policy.json`:

```json
"ghcr.io/lenucksi/caddy-rfc2136": [
  { "type": "sigstoreSigned",
    "keyPath": "/etc/pki/containers/caddy-rfc2136.pub",
    "signedIdentity": { "type": "matchRepository" } }
]
```

`/etc/containers/registries.d/ghcr.yaml`:

```yaml
docker:
  ghcr.io/lenucksi/caddy-rfc2136:
    use-sigstore-attachments: true
```
