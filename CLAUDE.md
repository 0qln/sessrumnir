# CLAUDE.md

Sessrúmnir (short: sess), the personal site of `0qln`. Named after Freyja's
hall: a public room in my home. A fun personal site, not a portfolio.

Looks and design rules are not decided yet and will live in `DESIGN.md`. Until
it exists, don't make design decisions; ask.

## Layout

- `web/` — the site. SvelteKit 3 with `adapter-static`, every page
  prerendered (`src/routes/+layout.ts`). Plain CSS, no Tailwind. The config is
  in `vite.config.ts`; SvelteKit 3 has no `svelte.config.js`.
- `ratatoskr/` — a small Rust (axum) backend, the only part that runs on the
  server. Serves everything under `/api/`.
- `flake.nix` — devshell and the two packages, `.#site` and `.#ratatoskr`.

## Develop

- `direnv allow` (or `nix develop`) for node, cargo, rustc, rust-analyzer,
  rustfmt, clippy.
- `web/`: `npm run dev`, `npm run check`, `npm run build` (writes `build/`).
- `ratatoskr/`: `cargo run`, `cargo clippy`, `cargo fmt`. Listens on
  `RATATOSKR_LISTEN`, default `127.0.0.1:3000`.
- Run both for the full site: the vite dev server proxies `/api/` to
  ratatoskr's default address, like nginx does on the server.

## Build

- `nix build .#site .#ratatoskr`.
- Flakes only see files git knows about: `git add` new files before building.
- After any change to `web/package-lock.json`, `npmDepsHash` in `flake.nix`
  must be updated: `nix build .#site` fails and prints the new hash.

## Deploy

- Runs on `lifbrasir` (an old laptop hosting services). Deployment lives in
  the dotfiles (`~/.dotfiles`, dendrite `sessrumnir`), which pull this repo as
  the flake input `github:0qln/sessrumnir`.
- nginx serves the static `.#site` build directly; there is no node on the
  server. `/api/` is proxied to ratatoskr, a systemd service whose
  `RATATOSKR_LISTEN` the dendrite sets.
- Served at `sess.07112025.xyz` and `sessrumnir.07112025.xyz`.
- To ship: push here, then in the dotfiles `nix flake update sessrumnir`,
  commit the lock, and `dots-lifbrasir switch`.

## Decided, not built yet

- **Ratatoskr, message in a bottle**: a squirrel in a corner of the page. A
  visitor can leave one short message (simple length limit) for the next
  visitor. Only ever one bottle. Checking whether a bottle exists must not take
  it; opening it does, so only the first visitor who chooses to open it reads
  it. No moderation.
- **Ginnungagap**: the 404 page. Also meant as the 404 for unknown subdomains
  on the whole server, so it must stand alone without the site's navigation.
- Crawling is disallowed (`web/static/robots.txt`).

## Working agreements

- Ask before design decisions; don't pick one silently.
- One commit per change.
