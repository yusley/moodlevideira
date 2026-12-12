# Tasks: Moodle na VPS de produção

**Design inputs**: [spec.md](spec.md), [plan.md](plan.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/deployment-contract.md](contracts/deployment-contract.md), [quickstart.md](quickstart.md)

**Prerequisite**: Complete the VPS readiness gate in US1 before running any container or changing the existing Nginx configuration. A failed or incomplete gate blocks deployment tasks.

**Tests**: The specification explicitly requests live integration, persistence, backup and isolated restore validation. These are operator-run validation tasks; no test framework is introduced.

## Phase 1: Setup

**Purpose**: Create the isolated Moodle project layout and safe project-scoped operations.

- [X] T001 Create `/opt/moodle/` and the planned `moodle/`, `scripts/`, `deploy/nginx/`, `backups/`, and `docs/` directories after confirming the path is unused or already the Moodle project.
- [X] T002 [P] Create `/opt/moodle/.gitignore` and `/opt/moodle/.dockerignore` to exclude `.env`, `.restic-password`, backups, local state, and credentials.
- [X] T003 [P] Create `/opt/moodle/.env.example` with non-secret settings for pinned Moodle/PHP/PostgreSQL/Redis/Restic releases, project/network names, domain, locale, backup retention, and remote backup target; leave secrets empty.
- [ ] T004 [P] Create `/opt/moodle/README.md` with the Moodle-only project boundary and copy the planning guide to `/opt/moodle/docs/quickstart.md`.
- [ ] T005 Create `/opt/moodle/Makefile` targets `install`, `up`, `down`, `restart`, `status`, `logs`, `backup`, `restore`, `update`, `healthcheck`, and `cron`, each explicitly scoped to Compose project `moodle` and no volume/global cleanup flags.

## Phase 2: Foundational

**Purpose**: Establish operational gates and rollback rules before the implementation stories.

- [ ] T006 Create `/opt/moodle/docs/architecture.md` with the separate-project topology, internal data network, shared proxy network, persistent volumes, and traffic boundaries from `contracts/deployment-contract.md`.
- [ ] T007 Create `/opt/moodle/docs/deployment.md` documenting the preflight gate, five-minute maintenance ceiling, approval point for disruptive actions, protected configuration backup, Nginx validation/reload, and rollback sequence.

## Phase 3: User Story 1 - Preservar e diagnosticar a VPS (Priority: P1)

**Goal**: Capture the actual VPS state and block deployment until capacity and dependencies are proven safe.

**Independent Test**: Run the read-only diagnostic, review the report for all required inventory and verify that no secrets or production changes were made.

### Validation for User Story 1

- [ ] T008 [P] [US1] Create `/opt/moodle/scripts/diagnostic.sh` to collect OS, architecture, CPU, memory, disk, Docker/Compose, running containers and resource use, networks, volumes, listening ports, firewall state, and redacted Nginx/Certbot/DNS facts without dumping environment variables.
- [ ] T009 [P] [US1] Create `/opt/moodle/docs/diagnostic-template.md` listing required observations, command outputs to retain, secret-redaction rules, and blocking conditions.
- [ ] T010 [US1] Run `/opt/moodle/scripts/diagnostic.sh` and record verified facts in `/opt/moodle/docs/vps-diagnostic.md`; redact secrets and stop if Moodle resource budget or OS/architecture compatibility is inadequate.
- [ ] T011 [US1] Inspect the existing Compose/Nginx/Certbot paths, network memberships, mounts, renewal hooks, certificates, DNS and firewall, then record exact paths and behavior in `/opt/moodle/docs/vps-diagnostic.md` without exposing secrets.
- [ ] T012 [US1] Back up the existing Nginx Compose file, Nginx/Certbot configuration and renewal-hook files to `/opt/moodle/backups/<UTC-timestamp>/`; record source paths/checksums in `/opt/moodle/backups/<UTC-timestamp>/manifest.txt` before any edit and never copy `.env` values into the manifest.
- [ ] T013 [US1] Record a pass/block decision and the approved resource budgets in `/opt/moodle/docs/deployment.md`; do not proceed to US2 unless DNS, disk, memory, CPU, Docker, proxy, certificates and rollback readiness pass.

**Checkpoint**: US1 passes only when the actual VPS diagnostic is complete, the pre-change proxy backup exists, and all blockers are resolved. No VPS results are assumed by this plan.

## Phase 4: User Story 2 - Acessar a Escola Videira (Priority: P1)

**Goal**: Deploy the isolated Moodle application at its HTTPS domain without disrupting the existing site.

**Independent Test**: Validate Compose/build and health, login to Moodle over HTTPS, upload a file, restart only the Moodle project, and verify the primary domain remains healthy.

### Implementation for User Story 2

- [ ] T014 [P] [US2] Create `/opt/moodle/moodle/Dockerfile` from a pinned official PHP 8.4 Apache image digest, download the official Moodle 5.3.2 release and verify its checksum, install only required PHP extensions including `pgsql` and `sodium`, and keep Moodle code owned/read-only for the web process.
- [ ] T015 [P] [US2] Create `/opt/moodle/moodle/apache.conf` with the Moodle 5.3 `/public` document root and restrictive directory rules; ensure Moodledata is not served by Apache.
- [ ] T016 [P] [US2] Create `/opt/moodle/moodle/php.ini` with `max_input_vars >= 5000` and conservative memory/upload/time limits derived from the approved VPS budget in `/opt/moodle/docs/vps-diagnostic.md`.
- [ ] T017 [US2] Create `/opt/moodle/moodle/config.php` using environment-provided secrets, HTTPS `wwwroot`, trusted proxy behavior, Redis-backed sessions/cache with authenticated Redis access, and persistent data paths; do not print secret values.
- [ ] T018 [US2] Create `/opt/moodle/docker-compose.yml` with isolated Moodle, PostgreSQL 17, authenticated Redis configured with a session-safe no-eviction policy, serial one-minute Moodle cron services, named persistent volumes, restart policies, healthchecks, Docker log rotation, approved resource limits, no public DB/Redis ports, and web-only membership/alias on the existing external proxy network.
- [ ] T019 [US2] Create `/opt/moodle/moodle/entrypoint.sh` to apply safe runtime permissions, refuse missing required secrets/configuration, wait for healthy dependencies, and start Apache without changing mounted Moodle code.
- [ ] T020 [US2] Create `/opt/moodle/scripts/install.sh` to install the pinned official Restic binary under `/opt/moodle/bin/restic` after SHA-256 verification, generate Moodle and repository secrets in mode-0600 files, require secure out-of-band storage of the repository password, initialize Moodle through the official CLI only when not installed, set requested site name/URL/language/timezone, and return without reinitializing an installed site.
- [ ] T021 [US2] Create `/opt/moodle/scripts/healthcheck.sh` for container-local web and dependency readiness checks without exposing credentials or publishing diagnostic details publicly.
- [ ] T022 [US2] Run `docker compose config --quiet` and build the Moodle image from `/opt/moodle/`; confirm every production image reference is pinned and the release checksum verifies before starting containers.
- [ ] T023 [US2] Create the external Docker proxy network only if inspection in `/opt/moodle/docs/vps-diagnostic.md` confirms it does not already exist; retain the Moodle internal network for database, Redis and cron isolation.
- [ ] T024 [US2] Add the existing Nginx service to the shared proxy network persistently using its discovered Compose file path recorded in `/opt/moodle/docs/vps-diagnostic.md`, after backing up that file; keep its original network and mounts.
- [ ] T025 [US2] Create `/opt/moodle/deploy/nginx/bootstrap.conf` and `/opt/moodle/deploy/nginx/cursos.familiavideira.com.conf` with ACME HTTP challenge handling, domain routing to alias `moodle-web`, forwarded host/protocol/client headers, upload/timeouts, and HTTPS redirect only after the Moodle certificate exists.
- [ ] T026 [US2] Adapt the vhost in `/opt/moodle/deploy/nginx/cursos.familiavideira.com.conf` to the inspected Nginx version so it re-resolves Docker alias `moodle-web` after recreation without a hard-coded container IP; validate with `nginx -t` before reload.
- [ ] T027 [US2] Confirm DNS in `/opt/moodle/docs/vps-diagnostic.md` resolves to the VPS, then request a separate Certbot certificate for `cursos.familiavideira.com`; if DNS is wrong, stop and document the exact A/AAAA record required.
- [ ] T028 [US2] Configure `/opt/moodle/docs/deployment.md` with the Certbot renewal hook for this certificate only, after verifying existing renewal hooks; use a successful-renewal deploy hook to reload Nginx and test renewal without replacing existing certificates.
- [ ] T029 [US2] Deploy the Moodle Compose project, apply the Nginx change with reload when possible, and record command outcomes in `/opt/moodle/docs/deployment.md`; recreate only Nginx if the inspected network setup requires it and the approved window allows it.

### Validation for User Story 2

- [ ] T030 [US2] Run the web, PostgreSQL, Redis and cron checks in `/opt/moodle/docs/quickstart.md` and record health, HTTPS, HTTP redirect, administrative login, upload, restart persistence, external-port scan, and `familiavideira.com` regression results in `/opt/moodle/docs/deployment.md`.
- [ ] T031 [US2] Simulate Moodle web unavailability and verify the existing Nginx and primary domain still start and respond; record evidence and recovery in `/opt/moodle/docs/deployment.md`.

**Checkpoint**: US2 passes only when Moodle works over HTTPS, data persists, DB/cache are private, cron runs, and the primary domain/certificate are unchanged and reachable.

## Phase 5: User Story 3 - Administrar cursos e usuários (Priority: P2)

**Goal**: Prepare a usable church learning platform using native Moodle functionality and approved access.

**Independent Test**: Provision an approved test student, create a course/activity, enroll the student, complete the activity, and confirm progress/reporting; verify minor-account provisioning remains blocked until church privacy and responsible-authorization safeguards are approved.

### Implementation for User Story 3

- [ ] T032 [US3] Update `/opt/moodle/scripts/install.sh` to disable unrestricted self-registration and apply native completion, course, role, app/mobile-service, locale, and session settings idempotently; configure SMTP only when credentials are supplied.
- [ ] T033 [US3] Document in `/opt/moodle/docs/maintenance.md` that access requests use the church's existing contact process, an administrator provisions accounts only after approval, and minor accounts remain blocked until the church approves privacy and responsible-authorization safeguards; include admin credential retrieval without printing secrets.
- [ ] T034 [US3] Add the suggested categories (Fundamentos cristãos, Discipulado, Escola de líderes, Formação ministerial, Estudos bíblicos, Ministérios) and their creation steps to `/opt/moodle/docs/maintenance.md` without inventing course content.
- [ ] T035 [US3] Add a compatibility/maintenance/need assessment for Custom Certificate, Attendance, Moove and Level Up XP to `/opt/moodle/docs/maintenance.md`; leave plugins uninstalled until a release is verified for Moodle 5.3 and the church requests it.

### Validation for User Story 3

- [ ] T036 [US3] Follow `/opt/moodle/docs/maintenance.md` to test approved adult and synthetic minor accounts, teacher/course/group/activity roles, and completion/reporting; verify minor creation is blocked until safeguards are signed off and unapproved users cannot enter, then record results in `/opt/moodle/docs/deployment.md`.

**Checkpoint**: US3 passes when only approved users gain access, minor access is gated by approved safeguards, native course roles and completion work, and no unverified plugin is installed.

## Phase 6: User Story 4 - Recuperar a plataforma (Priority: P2)

**Goal**: Produce consistent daily backups outside the VPS and prove recovery without touching production data.

**Independent Test**: Restore a verified backup into a distinct Compose project with distinct volumes, then confirm a test course/file can be read.

### Implementation for User Story 4

- [ ] T037 [US4] Create `/opt/moodle/scripts/backup.sh` to enter Moodle maintenance mode, stop cron/writes, create a PostgreSQL dump plus Moodledata/configuration/code-release/plugin manifest under `/opt/moodle/backups/`, snapshot the set to the encrypted remote Restic repository, verify it with `restic check`, enforce 30-day retention, and always exit maintenance mode safely.
- [ ] T038 [US4] Create `/opt/moodle/scripts/restore.sh` to validate a Restic snapshot ID and repository, require an explicitly isolated Compose project and volume prefix before restoring database/files, and refuse production targets by default.
- [ ] T039 [US4] Create `/opt/moodle/scripts/update.sh` to verify a pinned release, make and verify a pre-update backup, block if backup/preflight fails, update only the Moodle Compose project, and retain rollback artifacts.
- [ ] T040 [US4] Configure `/opt/moodle/Makefile` backup/restore/update targets to call the scripts with explicit confirmations and project scope, without deleting named volumes.
- [ ] T041 [US4] Add the daily schedule to the existing host scheduler at `/etc/cron.d/moodle-backup` (or the inspected systemd timer path if cron is unavailable), with a locked run, restricted log and output under `/opt/moodle/backups/`.
- [ ] T042 [US4] Document remote storage setup, encryption/access, retention, recovery order, restore prerequisites, RPO expectation of one daily interval, RTO of up to 24 hours, and rollback in `/opt/moodle/docs/disaster-recovery.md`.

### Validation for User Story 4

- [ ] T043 [US4] Run `/opt/moodle/scripts/backup.sh`, verify the remote Restic snapshot with `restic check`, and record snapshot ID and redacted outcome in `/opt/moodle/docs/disaster-recovery.md`.
- [ ] T044 [US4] Restore that backup through `/opt/moodle/scripts/restore.sh` into isolated project/volumes, verify the test course and file, measure recovery duration against the 24-hour target, and record that production was not written in `/opt/moodle/docs/disaster-recovery.md`.

**Checkpoint**: US4 passes only after both offsite integrity verification and isolated restore succeed.

## Phase 7: Polish and Cross-Cutting Concerns

**Purpose**: Complete operational documentation and close out verified evidence.

- [ ] T045 [P] Create `/opt/moodle/docs/architecture.md` traffic/resource diagram and list actual pinned release, image digests, containers, networks and ports from the completed deployment.
- [ ] T046 [P] Complete `/opt/moodle/docs/maintenance.md` with status/logs/cron/health commands and safe upgrade/rollback steps limited to the Moodle project.
- [ ] T047 Create `/opt/moodle/docs/validation-results.md` by marking every acceptance item as passed, failed or pending with evidence; never mark unrun production checks as passed.
- [ ] T048 Run the scenarios in `/opt/moodle/docs/quickstart.md` and reconcile pending/failing checks in `/opt/moodle/docs/validation-results.md` before declaring the deployment complete.

## Dependencies and Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependency; creates only the new project layout.
- **Foundational (Phase 2)**: Depends on setup; documents topology and operational gates.
- **US1 (Phase 3)**: Depends on foundational work; must pass before any container startup, DNS certificate request, or Nginx change.
- **US2 (Phase 4)**: Depends on US1 PASS, approved maintenance window, verified DNS, secured config backup, and configured remote backup destination.
- **US3 (Phase 5)**: Depends on US2 healthy Moodle deployment.
- **US4 (Phase 6)**: Backup tooling can be prepared after US1; live backup/restore validation depends on US2 healthy deployment and remote storage credentials.
- **Polish (Phase 7)**: Depends on all intended stories and deployment validations.

### User Story Dependencies

- **US1 (P1)**: Independent safety/readiness increment; blocks all changes on the VPS until passed.
- **US2 (P1)**: Depends on US1 because it changes the production edge proxy and starts persistent services.
- **US3 (P2)**: Depends on US2 because it configures and validates the running Moodle instance.
- **US4 (P2)**: Can prepare scripts after US1; final backup and isolated recovery tests depend on US2.

### Parallel Opportunities

- After T001, T002, T003 and T004 operate on different files and can be done in parallel.
- After US1 passes, T014, T015 and T016 are separate image configuration files and may be prepared in parallel; T018 integrates their paths and must follow them.
- T033/T034/T035 edit the same maintenance document, so perform sequentially.
- Backup and restore scripts (T037/T038) touch different files but require the same backup contract; they can be drafted in parallel after that contract is agreed.
- User stories are not all parallel in deployment: US2 depends on US1; US3 and live US4 validation depend on US2.

## MVP Strategy

The deployable MVP is **US1 + US2**: establish a proven safe baseline and deliver a working, isolated HTTPS Moodle with persistence and primary-site regression checks. US1 alone is only a readiness report, not the user-facing product. US3 and US4 are required before treating the installation as fully prepared for production operations.

## Format Validation

All task entries use a checkbox, sequential `T###` ID, optional `[P]`, required `[US#]` only in story phases, and an explicit file path. No test framework tasks are included; requested validations use the documented real services and record evidence.
