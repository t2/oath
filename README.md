<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/blood-oath-logo-dark.svg" />
    <source media="(prefers-color-scheme: light)" srcset="assets/blood-oath-logo.svg" />
    <img src="assets/blood-oath-logo.svg" alt="Oath Logo" width="168" />
  </picture>
</p>

<h3 align="center">Self-hosted document signatures, written in Blood.</h3>

<p align="center">
  One native binary. One SQLite file. Zero Node, zero Postgres, zero SaaS tax.<br/>
  Draw fields directly on multi-page PDFs, sign in-place, and seal agreements with SHA-256 hash chains.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/status-alpha-dc2626?style=flat-square" alt="Alpha Status" />
  <img src="https://img.shields.io/badge/written%20in-Blood%20v0.0.23-27272a?style=flat-square" alt="Written in Blood" />
  <img src="https://img.shields.io/badge/binary-~7.5%20MB-27272a?style=flat-square" alt="Single Binary" />
  <img src="https://img.shields.io/badge/license-MIT-52525b?style=flat-square" alt="MIT License" />
</p>

<p align="center">
  <img src="assets/blood-oath-illustration.svg" alt="Oath animated document signing illustration" width="420" />
</p>

---

> [!CAUTION]
> **Alpha Software — Do Not Use in Production Yet.**
>
> Oath is an early **alpha** experiment and has **not** undergone an independent security or legal compliance audit. It is written in **[Blood](https://blood-lang.org) (`v0.0.23`)**, which is itself pre-alpha — Blood's `std.crypto` and `tls` implementations are **unaudited**, and the language/stdlib carry no backwards-compatibility guarantees before 1.0.
>
> **Do not** rely on Oath for binding legal contracts, regulated clinical/financial workflows, or production customer data yet. Spin it up on a test box, break it, read the Blood code, and kick the tires!

---

## Why Oath?

Most open-source DocuSign alternatives ask you to wrangle a Next.js monolith, a Postgres cluster, a Redis queue, an S3 bucket, and gigabytes of `node_modules` just to get a two-page NDA signed.

**Oath takes the opposite bet:**

- **One 7.5 MB native binary + one `oath.db` file.** Compiles ahead-of-time to native machine code with embedded pure-Blood SQLite (`sql.sqlite`), Blood's native HTTP server & TLS client (`http`), and zero garbage-collection pauses.
- **Runs happily on a $4 VPS.** Instant cold starts, tiny memory footprint, and single-command SQLite backups (`oath backup`).
- **Capability-enforced by the compiler.** Every dependency in [`package.blood`](package.blood) explicitly declares what OS capabilities it can touch (`.Net`, `.Fs`, `.Clock`, `.Random`). No third-party package can silently phone home.
- **Clean, quiet UI.** Built with a restrained, flat editorial workspace — no banner clutter, no upsell modals, and vendored offline PDF.js served straight from the binary.

---

## What's Inside

### Multi-Page PDF Studio & In-Place Signing
- **Upload & render multi-page PDFs locally** via vendored PDF.js (zero external CDN required) at 2× Retina resolution.
- **Click-and-drag directly onto any page** to draw input boxes across all **9 field types**: `signature`, `initials`, `date`, `name`, `text`, `number`, `checkbox`, `dropdown`, and `radio`.
- **Sign live on top of the PDF** with a sticky progress bar, *"Next field ↓"* jump navigation, hand-drawn ink or calligraphic typed signatures, and locked green overlays for earlier signers' completed fields.

### Routing, Verification & Audit Trails
- **Up to 25 signers** with sequential, simultaneous, or **mixed signing order** (shared order groups), plus **CC recipients** who receive the final sealed copy without signing.
- **Hashed signing tokens** (`SHA-256` at rest) and optional per-signer **Access Code** or **6-digit One-Time Code (OTP)** gates that hide document content until verified.
- **Tamper-evident hash chains:** Every view, verification, correction, and signature appends to a `SHA-256` hash-chained audit trail sealed at completion.
- **Zero-upload `/verify` page:** Drop a PDF in the browser to compute its raw `SHA-256` locally via Web Crypto and verify it against Oath's sealed records — the file never leaves your device.
- **Full envelope lifecycle:** Drafts, editable deadlines (3–90 days) with auto-expiration, reminders (1/2/3/7d), email correction with immediate token rotation, copy-to-draft, 14-day cancelable soft-delete, RFC 4180 Audit CSV, and pure-Blood **Signed PDF** + browser **Flattened PDF** downloads.

### Templates, Bulk Send & Branding
- **Save any envelope as a template** preserving role placeholders, signing order, and placed PDF fields.
- **Bulk CSV send** up to 200 envelopes from a single template in one batch.
- **Custom organization branding** (name, logo, brand color, support/legal links, `/electronic-signatures` disclosure) and a pluggable Blood `Mailer` layer (zero-account local **Email Outbox** by default, or live **Resend API** when `RESEND_API_KEY` is set).

### Team Security, SSO & Compliance *(Alpha)*
- **Accounts & Roles:** First-run `/setup` wizard (optional `SETUP_TOKEN`), `Argon2id` password hashing, `HttpOnly` sessions with idle timeout, 10-attempt lockout, signup domain allowlist, Admin/Member roles, and **Mine / Everyone's** views (drafts stay private to their creator).
- **2FA & OIDC SSO:** RFC 6238 **TOTP** authenticator setup + 8 single-use backup codes, and **OpenID Connect (PKCE S256)** SSO (Okta, Entra ID, Google Workspace, generic OIDC).
- **Governance:** Site-wide security audit log + optional JSON stdout **SIEM** stream, configurable document retention sweep, **GDPR** signer data export & right-to-erasure anonymization, and **21 CFR Part 11 Mode** *(experimental — signature meaning, password re-auth at sign time, deletion disabled)*.

### Developer Platform (API v1, Webhooks & Embed)
- **REST API v1 (`/api/v1/*`)** authenticated with SHA-256 hashed `oath_sk_...` Bearer keys and a live **OpenAPI 3.1** spec at `/api/v1/openapi.json`.
- **HMAC-SHA256 Signed Webhooks** (`X-Oath-Signature: t=...,v1=...`) across `sent`, `viewed`, `signed`, `completed`, `declined`, `voided`, and `expired` with test pings, delivery logs, and retries.
- **Embedded Signing:** Chromeless `/sign/{token}?embed=1` mode with `postMessage` lifecycle events and admin-configured `Content-Security-Policy: frame-ancestors`.

---

## Quick Start

### Try Locally (Native Binary)

Requires the [Blood toolchain](https://github.com/anomalyco/blood) (`v0.0.23`) and Clang 16+:

```sh
git clone https://github.com/t2/oath.git && cd oath
blood build oath.main -o ./oath
./oath --port 8080 --db oath.db
```

Open **`http://localhost:8080`** (or **`http://localhost:8080/setup`** to enable team accounts, 2FA, and compliance).

---

### Deploy on a Private VPS (2 Minutes — Auto-HTTPS)

Point an `A` DNS record for your domain (e.g. `sign.yourdomain.com`) to your VPS IP, then:

```sh
git clone https://github.com/t2/oath.git && cd oath
cp .env.example .env
# Edit .env: set OATH_DOMAIN, OATH_BASE_URL, SETUP_TOKEN, and optionally RESEND_API_KEY
docker compose --profile tls up -d --build
```

Caddy automatically provisions and renews Let's Encrypt HTTPS certificates, Oath binds privately behind it with `OATH_TRUST_PROXY=1`, and your SQLite database persists in the `oath_data` Docker volume.

#### Alternative Self-Hosting Modes
- **Local Docker test (no TLS):** `docker compose up -d --build` → `http://localhost:8080`
- **Cloudflare Tunnel (zero open inbound ports):** set `CLOUDFLARE_TUNNEL_TOKEN` in `.env` and run `docker compose --profile tunnel up -d --build`
- **Bare-metal Linux (`systemd`, no Docker):** copy `./oath` + `vendor/` to `/opt/oath`, install [`deploy/oath.service`](deploy/oath.service) to `/etc/systemd/system/`, create `/var/lib/oath`, and run `systemctl enable --now oath`
- **One-line SQLite backup:**
  ```sh
  docker compose exec oath oath backup /data/oath-$(date +%F).db --db /data/oath.db
  ```

---

## CLI & Configuration

```sh
oath [--host ADDR] [--port PORT] [--db PATH] [--base-url URL] [--trust-proxy]
oath backup <dest.db> [--db PATH]
oath restore <src.db> [--db PATH]
```

| Flag / Env Var | Default | Purpose |
|---|---|---|
| `--host` / `OATH_HOST` | `127.0.0.1` | Bind address (`0.0.0.0` inside containers) |
| `-p, --port` / `PORT` | `8080` | HTTP listen port |
| `--db` / `OATH_DB` | `oath.db` | SQLite database file path |
| `--base-url` / `OATH_BASE_URL` | `http://host:port` | External URL for signing links, OIDC callbacks, and OpenAPI |
| `--trust-proxy` / `OATH_TRUST_PROXY=1` | off | Trust `X-Forwarded-For` behind Caddy, Nginx, or Cloudflare Tunnel |
| `SETUP_TOKEN` / `OATH_SETUP_TOKEN` | unset | Optional one-time token guarding `/setup` admin initialization |
| `RESEND_API_KEY` | unset | Enables live email delivery via Resend (defaults to local SQLite outbox) |

---

## Architecture at a Glance

The entire backend, crypto layer, PDF writer, HTML certificate renderer, and embedded web studio live in **14 clean Blood modules** (~12K lines total):

| File | Responsibility |
|---|---|
| [`main.blood`](main.blood) | CLI flags, `backup`/`restore`, SQLite open, Blood effect/service wiring |
| [`server.blood`](server.blood) | HTTP router, session/Bearer auth guards, CSP headers, REST API v1 |
| [`store.blood`](store.blood) | Core envelope engine, 9 field types, mixed routing, OTP/access codes, hash chains |
| [`auth.blood`](auth.blood) | Argon2id auth, 10-attempt lockout, TOTP 2FA, OIDC SSO, SIEM, retention, GDPR, Part 11 |
| [`dev.blood`](dev.blood) | Hashed API keys, HMAC-SHA256 signed webhooks, retry queue, OpenAPI 3.1 |
| [`templates.blood`](templates.blood) | Reusable templates, save-as-template, RFC 4180 bulk CSV send, branding, outbox |
| [`pdf.blood`](pdf.blood) | Native pure-Blood `%PDF-1.4` signed execution record & certificate generator |
| [`crypto.blood`](crypto.blood) | SHA-256, raw base64 fingerprinting, Argon2id, RFC 6238 TOTP, HMAC-SHA256, PKCE |
| [`mail.blood`](mail.blood) | Pluggable `Mailer` service (`Outbox` + `Resend` via `http.Client`) |
| [`certificate.blood`](certificate.blood) | Standalone branded HTML Completion Certificate |
| [`logo.blood`](logo.blood) | Typographic drop-in-`O` SVG wordmark, favicon, and flat signing illustration |
| [`web.blood`](web.blood) | Embedded SPA workspace, PDF.js draw-on-canvas studio, in-place signing |
| [`model.blood`](model.blood) | Shared SQLite rows & JSON request/response types |
| [`oath_tests.blood`](oath_tests.blood) | 10 in-memory end-to-end tests covering all 4 milestones + HTTP loopback |

---

## Development & Testing

```sh
blood test     # Run all 10 unit + full HTTP loopback tests in-memory
blood check    # Type, ownership, and capability verification
blood lint     # Static lint checks (0 findings)
blood build oath.main -o ./oath
```

## License

MIT — see [LICENSE](LICENSE).
