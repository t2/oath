# Oath

An open-source, self-hosted document signature platform written **100% in [Blood](https://blood-lang.org)** — compiled into a single native executable with embedded SQLite (`sql.sqlite` / `bsqlite`), Blood's native HTTP server & TLS client (`http`), SHA-256 hash-chained audit logs (`std.crypto`), and an embedded web UI.

> **Pre-alpha notice:** Blood (`v0.0.23`) is pre-alpha and its `std.crypto` primitives are unaudited. Oath is an open-source self-hosted prototype and not a substitute for audited production legal infrastructure.

## Features

- **100% Blood single native binary** — Zero Node, zero Postgres, zero external runtime dependencies. Everything runs from one executable + one SQLite file (`oath.db`).
- **Multi-page PDF canvas & 9 field types** — Upload multi-page PDFs (rendered locally via vendored PDF.js), click-and-drag directly onto any page to draw `signature`, `initials`, `date`, `name`, `text`, `number`, `checkbox`, `dropdown`, and `radio` boxes, and let signers fill & sign live in-place on top of the PDF.
- **Flexible routing & CC** — Sequential, simultaneous, or mixed signing order (shared order numbers), plus CC recipients who receive the sealed copy without signing.
- **Signer identity checks & hashed links** — Signing tokens indexed by SHA-256 hash; optional **Access Code** or **6-digit One-Time Code (OTP)** gate hides the document until verified.
- **Full envelope lifecycle** — Drafts, editable deadlines (3–90 days) with auto-expiration, automatic & manual reminders (1/2/3/7d), correct signer email (rotates token & revokes old link), copy to new draft, 14-day cancelable soft-delete, RFC 4180 Audit CSV, and pure-Blood **Signed PDF** + client-side **Flattened PDF** downloads.
- **Reusable templates & Bulk CSV send** — Save any envelope as a template (preserving roles & placed fields) and bulk-send up to 200 envelopes from a CSV.
- **Team accounts, 2FA & OIDC SSO** — First-run setup wizard (`SETUP_TOKEN`), `Argon2id` password hashing, HTTP-only sessions with idle timeout, 10-attempt lockout, signup domain policy, Admin/Member roles, **Mine / Everyone's** scoping (drafts stay private), RFC 6238 **TOTP 2FA** + 8 single-use backup codes, and **OpenID Connect (PKCE S256)** SSO.
- **Governance, SIEM, GDPR & 21 CFR Part 11** — Site-wide security audit log + optional JSON stdout SIEM stream, configurable document retention sweep, GDPR signer data export & right-to-erasure anonymization, and **21 CFR Part 11 Mode** (signature meaning + password re-auth at sign time, deletion disabled).
- **Developer platform (API v1, Webhooks & Embed)** — Hashed `oath_sk_...` Bearer API keys, full `/api/v1/*` REST API with live `/api/v1/openapi.json` (OpenAPI 3.1), HMAC-SHA256 signed webhooks (`X-Oath-Signature: t=...,v1=...`) with delivery history & retry, and chromeless embedded signing (`/sign/{token}?embed=1`) with configurable `frame-ancestors` CSP.
- **Custom organization branding & pluggable Mailer** — Org name, logo, brand color, support/legal URLs, `/electronic-signatures` disclosure, local SQLite **Email Outbox**, or live **Resend API** via `RESEND_API_KEY`.
- **Public zero-upload `/verify` page** — Fingerprints local PDFs/files client-side with Web Crypto SHA-256 so documents never leave the verifier's device.

## Quick Start

### Run locally (native binary)

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood build oath.main -o ./oath
./oath --host 127.0.0.1 --port 8080 --db oath.db
```

### Deploy to a Private VPS (2 Minutes — Auto-HTTPS)

Point an `A` DNS record for your domain (e.g. `sign.yourdomain.com`) to your VPS IP, then:

```sh
git clone https://github.com/t2/oath.git && cd oath
cp .env.example .env
# Edit .env: set OATH_DOMAIN, OATH_BASE_URL, SETUP_TOKEN, and optionally RESEND_API_KEY
docker compose --profile tls up -d --build
```

That’s it — Caddy automatically provisions and renews Let’s Encrypt TLS certificates, Oath binds privately behind it with `OATH_TRUST_PROXY=1`, and your SQLite database persists in the `oath_data` Docker volume. Open `https://sign.yourdomain.com/setup` to create your Admin account.

#### Other self-hosting options

- **Local testing (no TLS):** `docker compose up -d --build` → open `http://localhost:8080`
- **Cloudflare Tunnel (zero open inbound ports):** set `CLOUDFLARE_TUNNEL_TOKEN` in `.env` and run `docker compose --profile tunnel up -d --build`
- **Bare-metal Linux (`systemd`, no Docker):** copy `oath` + `vendor/` to `/opt/oath`, copy [deploy/oath.service](deploy/oath.service) to `/etc/systemd/system/`, create `/var/lib/oath`, and run `systemctl enable --now oath`
- **One-line backups:**
  ```sh
  docker compose exec oath oath backup /data/backup-$(date +%F).db --db /data/oath.db
  ```

### CLI & Self-Hosting Flags

```sh
oath [--host ADDR] [--port PORT] [--db PATH] [--base-url URL] [--trust-proxy]
oath backup <dest.db> [--db PATH]
oath restore <src.db> [--db PATH]
```

| Flag / Env | Default | Purpose |
|---|---|---|
| `--host` / `$OATH_HOST` | `127.0.0.1` | Bind address (`0.0.0.0` for containers/VPS) |
| `--port` / `$PORT` | `8080` | HTTP port |
| `--db` / `$OATH_DB` | `oath.db` | SQLite database file path |
| `--base-url` / `$OATH_BASE_URL` | `http://host:port` | Public URL used in email signing links |
| `--trust-proxy` / `$OATH_TRUST_PROXY=1` | off | Trust `X-Forwarded-For` behind Caddy/Nginx |
| `$RESEND_API_KEY` | unset | Enables live Resend email delivery (otherwise local outbox) |
| `$SETUP_TOKEN` / `$OATH_SETUP_TOKEN` | unset | Optional guard token required on first-run `/setup` admin creation |

## Development & Tests

```sh
blood test
blood check
blood lint
```

## License

MIT — see [LICENSE](LICENSE).
