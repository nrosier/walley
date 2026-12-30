# Changelog

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

Nothing yet.

## [0.7.4] - 2026-12-30

### Security

- The runtime image now requires busybox, busybox-binsh and ssl_client 1.38.0-r13 or higher (the pinned base ships 1.38.0-r9), which fixes CVE-2026-38755 (issue 304) and CVE-2026-124747 (issue 284). All three come from the same busybox source package, so they move together. This is image hygiene: the container runs node directly and never uses ash or busybox wget, the same severity class accepted on issue 236.

## [0.7.3] - 2026-12-30

### Security

- The lockfile moves es-toolkit to 1.54.0 (issue 301), which fixes the high advisory GHSA-mc5p-3gj7-h877 (pulled in by @actual-app/core), and minimatch to 11.0.31, which fixes the moderate advisory GHSA-p9q2-3w37-w9wr. `npm audit fix` resolved both, so no `overrides` entry was needed and package.json is unchanged. The same run also moved the patch and minor versions of brace-expansion, @isaacs/nonrecursive-glob-match, cross-spawn and semver inside their existing ranges. glob stays at 14.0.7. There is one copy of each package.

### Changed

- Dependency updates, with no user-visible change expected. Runtime: nodemailer 11.4.1 (a major bump from 10.6.4; Walley's verification and already-registered mail is unchanged), fastify 5.12.10, @fastify/cookie 11.1.6, lucide-react 1.97.0 and radix-ui 1.10.1. Development: eslint 10.17.0, typescript-eslint 8.79.0, vite 8.4.6, @vitejs/plugin-react 6.4.0, tsx 4.23.18, jose 6.3.1, jsdom 31.3.0, globals 17.15.1, @types/node 26.6.12 and @types/react 19.3.4. The Node 26 Alpine base image digest and the github/codeql-action in CI are also newer.
- Lint fixes for the stricter rules in typescript-eslint 8.79. No behaviour change.

## [0.7.2] - 2026-12-06

### Security

- The lockfile moves glob to 14.0.7 and minimatch to 11.0.10 (issue 270), which fixes the glob advisories GHSA-qxr8-q827-836c and GHSA-c6wh-w8c3-cv3g and the minimatch advisory GHSA-3924-r96c-gp9w. Both are production dependencies through @fastify/static and ship in the runtime image; there is one copy of each.
- The runtime image now requires libcrypto3 and libssl3 3.5.10-r0 or higher (the pinned base already ships them), so a later base change cannot go below that floor (issue 270).

### Changed

- The Walley icon replaces the favicon (with an apple-touch-icon for home screens), and the login and verify-email pages show it as the brand mark.

## [0.7.1] - 2026-11-19

### Security

- The runtime image upgrades Alpine `libcrypto3` and `libssl3` to 3.5.9-r1 or later, which fixes CVE-2026-107496 (issue 236) and CVE-2026-88822, CVE-2026-88823, CVE-2026-95691 and CVE-2026-95692. Walley does not use the affected code path: Node uses its own bundled OpenSSL, and Walley does no CMS or elliptic-curve encryption.
- Upgrades @fastify/static to 10.1.12, which fixes CVE-2026-130811. With dotfile denial and directory listing enabled, a denied dot-directory such as `/.git/` could list its contents. Walley does not enable directory listing.

### Changed

- Dependency updates: @fastify/static 10.1.12 and lucide-react 1.76.0 in the runtime; jose 6.2.18, vitest 5.1.1 and typescript-eslint 8.73.0 in development; the dependency-review GitHub Action v5.0.1 in CI. No user-visible change is expected.

## [0.7.0] - 2026-11-16

### Added

- Currency rate margin (issue 229): a foreign-currency pair now stays in sync when the converted Wallos amount differs from the Actual amount by at most a margin of 2 minor units or a set percentage of the Actual amount, whichever is larger (2% by default, 0 to 10% in steps of 0.5 in Settings under "Currency rate margin"; 0 turns it off), as long as the Wallos price in its own currency and its currency have not changed. Rate moves and rounding no longer flag a Mismatch; a real price or currency change still does. Synced rows show "Within rate margin" and the diff modal shows the difference and the margin.

### Changed

- The Matching settings form now checks its values in Walley instead of with the browser's own validation, so the tolerance control's out-of-range error also appears inline (issue 229). The Settings number inputs are narrower and the Dutch step is shown with a comma (issue 229).
- Two database migrations (0012 and 0013) add the baseline columns and the new setting. Existing data is kept and the new columns fill in on the next check (issue 229).
- Dependency updates: nodemailer 10.6.0 and eslint-plugin-react-refresh 0.5.8. No user-visible change is expected.

## [0.6.0] - 2026-11-14

### Added

- Currency differences in the diff modal (issue 223). For a subscription priced in a foreign currency, the modal now shows the Wallos price in its own currency, the rate and where the rate comes from (Wallos or your own override), and you can set or clear that subscription's rate override there. A new confirmed action, "Change Wallos currency to <budget currency>", sets the Wallos subscription's currency to the budget currency and its price to the Actual amount. It never writes to Actual, which has one currency per budget. It is refused when the budget currency is not in your Wallos currency list, and the pair stays a mismatch if other fields still differ.

### Changed

- In the diff modal the buttons and the rate field keep keyboard focus while a request is pending or after it fails, focus after Unlink moves to the next row instead of the page, and a currency code that is not an ISO code (for example `US$`) no longer crashes the modal (issue 223).
- The session tests no longer race a slow directory create, and the secret scan ignores the fake sentinel strings used by the leak tests (issue 225). No user-visible change.

## [0.5.1] - 2026-11-14

### Fixed

- Create modals keep keyboard focus on the Create button while a create is pending or has failed, instead of dropping it to the page (issue 215).

### Changed

- The full test suite no longer flakes under load (issue 216).
- Dependency updates: better-sqlite3 13.2.0, openid-client 6.9.0, lucide-react 1.73.0, @fastify/static 10.1.11 and eslint 10.15.0. No user-visible change is expected.

## [0.5.0] - 2026-11-13

### Added

- Sync Dashboard keyboard help (issue 170): a "Skip to linked pairs" link is the first dashboard stop when linked pairs are shown, screen readers hear the outcome of Link, Create, Ignore, Restore, Unlink, Recreate and Link to another item, and a visible hint explains the arrow keys.

### Changed

- On the Sync Dashboard each row cell is now a single tab stop. Left and Right arrow keys (and Home and End) move between that cell's actions (issue 170).
- After a successful Create in Actual Budget or Create in Wallos, focus moves to the primary action of the next row on that side (or the previous one), instead of the search box. The search box is used only when no other row is left (issue 58).
- The About dialog, the Create modals, the Link dialog, the Unlink confirmation and the Recreate and diff modals are covered by rendered accessibility tests for focus, labels and keyboard use (issue 58).
- Dependency updates: better-sqlite3 13.1.1, nodemailer 10.5.0, lucide-react 1.72.0, tailwindcss and @tailwindcss/vite 4.3.5, vite 8.3.8, jsdom 31.0.1, @vitejs/plugin-react 6.3.0, typescript-eslint 8.72.2, concurrently 10.0.7 and jose 6.2.17, plus a newer Node 26 Alpine base image digest. No user-visible change is expected.

## [0.4.5] - 2026-11-08

### Security

- The runtime image upgrades Alpine `zlib` to 1.4-r0 or later, which fixes CVE-2026-4738 (issue 197).

## [0.4.4] - 2026-11-07

### Added

- Security scan workflow (issue 194, PR 195). On every push and pull request to `main`, on a weekly schedule (Mondays 04:00 UTC) and on manual dispatch, it builds a CycloneDX SBOM with Syft, scans it with Grype, and scans the repository files and the built Docker image with Trivy. SARIF results go to Code Scanning under the categories `grype`, `trivy-fs` and `trivy-image`, the SBOM is kept as a build artifact, and on the scheduled run a High or Critical finding opens or updates a GitHub issue labelled `security`. Report-only: it does not fail the build.

## [0.4.3] - 2026-11-06

### Security

- The runtime Docker image no longer ships npm, npx or corepack. The vulnerable copies of undici, ip-address, brace-expansion, minimatch, glob and postcss-selector-parser flagged by HarborGate lived inside npm's own bundled modules in the Node base image, and Walley never uses them at run time. If you ran npm inside the container, use your own image or `docker run` another image instead.

### Fixed

- Keyboard focus (issue 58 walkthrough): the About dialog and the Create in Actual Budget / Create in Wallos modals now return focus to the control that opened them, and the Create modals start on their first field. Run Sync Check, Test Connection, Load budgets and the Save buttons stay focused while busy (they are `aria-disabled` instead of `disabled`), and Load budgets announces how many budgets loaded. After Confirm on the verify-email page and after Ignore Diff, focus moves to the result or the row instead of the page body. Failed sign-in marks the login fields invalid and points them at the error.
- Keyboard focus (issue 58, N1): after Cancel or Escape on the Unlink confirmation, the Link dialog or the Recreate modals opened from a linked row's More actions menu, focus returns to that row's More actions button instead of the search box. After a confirmed unlink, create or link the row is gone and focus still goes to the search box.
- The primary button focus ring showed white for the first moments in the light theme. It is now always the indigo ring colour.
- The Run Sync Check spinner and the loading skeletons stop animating when the system asks for reduced motion.

## [0.4.2] - 2026-11-06

### Added

- Docker images published to `ghcr.io/nrosier/walley` are now signed with cosign keyless signing. The Docker workflow signs the image digest and verifies the signature before the job ends. The README explains how to verify an image.

## [0.4.1] - 2026-11-06

### Changed

- The Docker image now records the commit it was built from in the standard `org.opencontainers.image.revision` label. The Docker workflow sets it on every build.
- The container base image is now Node.js 26.
- A weekly workflow deletes stale remote branches. It is repository maintenance and has no effect on the app.

## [0.4.0] - 2026-11-02

### Added

- Click the name of a synced item on the Sync Dashboard to see how it is set up on that side: the Wallos subscription, or the Actual Budget schedule. The card is read-only.

### Changed

- Dependency updates for lucide-react, globals, jose, @actual-app/api, cn, openid-client, fastify and @vitejs/plugin-react. No user-visible change is expected.

## [0.3.1] - 2026-10-30

### Changed

- The Sync Dashboard reuses each account's Wallos and Actual data for five minutes, so reloading the page no longer calls both services every time. Run Sync Check and Refresh always fetch fresh data.
- Changes you make directly in Wallos or Actual Budget can take up to five minutes to appear on the dashboard. Saving a Walley action or a Wallos or Actual settings change refreshes the data at once.

## [0.3.0] - 2026-10-30

### Breaking

- The Matches tab and the /matches page are removed. Linked pairs are on the Sync Dashboard; old /matches links now show a Page not found page.

### Added

- A Page not found page for unknown addresses, with a link back to the Sync Dashboard.
- Recreate, Link, Review and Unlink actions on the Sync Dashboard, where the Matches actions used to be.
- A counts line on the Sync Dashboard for linked pairs, with a cue on pairs whose amounts differ.
- A desktop sticky header for the Sync Dashboard columns, from 768px wide.
- An app footer with the version, a copyright line and an About dialog.

### Changed

- The Sync Dashboard runs a sync check when it loads. Run Sync Check stays as a manual refresh.
- Linked pairs and their actions are on the Sync Dashboard grid; below 768px a pane switch shows one side at a time instead of a scrolling table.

## [0.2.3] - 2026-10-30

### Changed

- Payee search in the Create Actual Budget modal is covered by rendered tests for filtering, no-match, selection and keyboard use.

## [0.2.2] - 2026-10-30

### Added

- Payee search in the Create Actual Budget modal, in a searchable popover.

### Fixed

- Linked pairs whose Wallos name contains an HTML entity such as & no longer show as differing after the update. The diff for such a pair shows no changed fields, and the stored baseline is updated silently.

## [0.2.1] - 2026-10-30

### Fixed

- Wallos subscription names with HTML entities such as & are shown and matched by their real name.
- Linked pairs whose Wallos name contains an entity show one mismatch after the update; resolve it with Ignore Diff or Overwrite Actual.

## [0.2.0] - 2026-10-30

### Added

- Favicon for the web app.

### Changed

- Disabled Wallos subscriptions are no longer shown or matched, so they cannot be linked or created in Actual Budget.
- Completed Actual Budget schedules are no longer shown or matched, so they cannot be linked or created in Wallos.
- Linked pairs whose Wallos item is now disabled, or whose Actual schedule is now completed, appear as orphaned.
- Warnings are shown in amber, and errors in red.
- The Docker image publishes `0.x.y`, `0.x` and `latest` tags for each release.

## [0.1.0] - 2026-10-30

### Added

- Multi-user accounts, each with its own Wallos and Actual Budget settings.
- Sign in with email and password, or with a single OpenID Connect button in OIDC mode.
- Local registration with email verification by a single-use link that expires after 24 hours.
- Registration toggle in Settings, controlled by the admins listed in `ADMIN_EMAILS`.
- Encrypted storage of Wallos API keys, Actual Budget passwords and sync keys.
- Wallos subscription and Actual Budget schedule integration, with currency conversion.
- Automatic matching of subscriptions and schedules by name and amount within a set tolerance.
- Sync Dashboard showing unlinked Wallos and Actual items side by side, with Link, Create, and Ignore actions.
- Mismatch detection with a diff modal offering overwrite, ignore, and unlink options.
- Matches view with status badges, showing ignored items on request, and restore for ignored items.
- Settings page for Wallos, Actual Budget, matching tolerance, and account security.
- Light and dark themes, with English and Dutch interface text.
- Docker image and compose example for self-hosting.

### Changed

- Redesigned app shell, Matches table, create dialogs, and login screen.
- Muted text colour adjusted so it meets 4.5:1 contrast on every light surface.

### Fixed

- Keyboard focus ring and sticky Matches header.
- Sync Dashboard no longer shows a stale "not set up" status after saving settings.
- Account settings report a session-expired message instead of failing silently.

### Security

- Per-IP rate limits on sign-in, registration, password change, and email verification.
- Verification tokens are burned after repeated wrong passwords or guesses.
- Trusted proxy addresses are validated, so client IPs cannot be forged past the rate limit.
- Every user data query is scoped to the signed-in user.

[Unreleased]: https://github.com/nrosier/walley/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/nrosier/walley/releases/tag/v0.1.0
