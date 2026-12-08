# Security test report

Verification date is 2026-11-30. JUnit and Compose confirmed deny-by-default application routes, aggregate-only health, security headers, and the lack of a session cookie on health. MySQL has no host binding. Only the backend and MySQL join the Compose internal data network. The frontend CSP limits scripts to the same origin and allows local blob resources for file textures. The file loader rejects external resources, malformed headers and excessive accessor sizes.

The npm audit returned zero vulnerabilities. Gitleaks reported zero findings in the files eligible for Git. The generated environment and local evidence are excluded. The CI workflow retains CycloneDX npm inventory and image vulnerability reports.

| Runtime image | Critical | High | Medium | Disposition |
| --- | ---: | ---: | ---: | --- |
| Spring Boot 4.2 and Temurin Java 21 | 0 | 0 | 4 | Spring Boot upgrade removed the previous Java findings. Review remaining Alpine packages before any shared release |
| Nginx 1.30.8 alpine-slim | 0 | 0 | 1 | Switching to the slim image removed the previous libxml2 findings |
| Official MySQL 8.4.13.1 image | 2 | 33 | 39 | High and critical flags relate to the packaged Python dependencies and the Go runtime in `gosu`. Use a patched trusted image or complete risk disposition before shared delivery |

Counts are Trivy reports, with findings counted per scanned target. The database image also had seven low and one unknown. The database remains loopback-inaccessible and is used for this local foundation. Full Trivy results and commands are retained in ignored `.harness/logs/`. No ASVS certification or shared deployment readiness is claimed.

The CAD smoke check verified anonymous reads through loopback, HTTP 403 for denied routes and methods, HTTP 404 for unlisted IDs and static file requests, no-store responses and SHA-256 integrity for all four models. Catalog assets live in the ignored read-only mount. Shared deployment awaits approved corporate identity and TLS.

## Module 04 CAD intake

The local CAD routes enforce an operator allowlist and accept only evaluation-class entries. They reject unapproved, restricted and synthetic IDs, duplicate or malformed catalogs, absent assets, final symlink files and size mismatches. A read-only trusted directory remains part of the operating model. The browser checks hashes, validates static GLB structure and bounds resource decode before opening it. Local preview files stay on the device. The compatibility endpoint retains its existing separate authorization and evidence rules. Corporate access controls and storage approval remain deployment prerequisites. [Module 04 report](../modules/MODULE_04_REPORT.md)

## Module 05 control review

The review applied selected [OWASP ASVS 5.0.0](https://asvs.owasp.org/), [OWASP Top 10:2025](https://top10.owasp.org/) and [API Security Top 10](https://api-security.owasp.org/) controls. Testing used loopback and disposable local resources. It did not exercise third-party targets or grant shared access.

| Control | Evidence |
| --- | --- |
| Authentication and authorization | Standalone web returned 403 in a network-isolated runtime. Closed Spring refused known catalog, CAD and administrative routes. Local tests checked anonymous denial, wrong credentials, reader role denial, valid admin draft creation, audit consistency and no session cookie. |
| SQL, filters and object scope | Named parameters and sort/filter allowlists restrict query inputs. Malformed parameters return a generic problem response. Tests checked exact lookup, private source exclusions, pending rows and revision-specific compatibility. |
| Cross-origin, script and headers | No cross-origin grant for the admin write. The exception for local Basic auth is scoped to its JSON-only POST, without an admin browser form. Nginx enforces same-origin scripts and blocks framing. React displays source strings as text and accepts HTTPS source links. |
| Input and bulk resource use | Admin body is capped at 16 KiB through Nginx. Server validation rejects unknown JSON properties and read queries enforce pagination, supported filters and limits. Docker mounts CAD storage read-only. |
| Asset isolation | CAD smoke verified all four SHA-256 values and denied unlisted, static and synthetic assets. Browser tests rejected invalid GLBs and manifests, preserved the text alternative and exercised forced WebGL context failure. |
| Observability and secrets | Health is aggregate-only. Swagger and detailed Actuator routes are denied. The local Nginx access format omits search query values and request headers. No committed Git history or configured remote was present during the check. |
| Recovery | The logical backup and restored schema matched and the Spring integration checks passed on the restored data. Corporate recovery objectives, secret rotation and log handling remain operation decisions. |

The image scan found BusyBox and OpenSSL fixes in the trusted Alpine repository before the parent image digests were refreshed. The Dockerfiles pin the corrected versions. The database remains the official MySQL 8.4 image on the isolated data network. Its unresolved findings include packaged Python libraries and the Go standard library in `gosu`. The review does not infer safety from package presence or network containment. High and critical findings continue to block circulation. [Readiness register](../deployment/INTERNAL_READINESS.md)

### Runtime scan after application image patching

Trivy 0.71.1 used a vulnerability database refreshed on 2026-12-02. Counts are findings per scanned target and installed package. The scan rechecked all three running image IDs. The npm lockfile audit reported zero findings. CycloneDX inventories cover the npm lockfile and all three images. Gitleaks checked the eligible working-tree files locally with redaction.

| Final image | Critical | High | Medium | Low | Unknown | Release disposition |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Spring backend | 0 | 0 | 4 | 0 | 0 | Nine high findings cleared after Alpine fixes. Review remaining medium findings for shared use. |
| Nginx frontend | 0 | 0 | 1 | 0 | 0 | Seven high findings cleared after Alpine fixes. Review the remaining medium finding for shared use. |
| MySQL | 2 | 42 | 39 | 7 | 1 | Open. Blocks circulation of the candidate. |

The Trivy scan of the original digest confirms 2 critical and 42 high findings. These are nine Oracle Linux `sqlite-libs` findings, nine Python package findings bundled in MySQL Shell, and 26 Go standard library findings in `gosu`. None is a MySQL Server code finding. The 2026-11-30 preserved JSON was made with an older vulnerability database and reported only 33 high findings; it omitted the nine SQLite CVEs. The current complete scan artifacts are under ignored `.harness/logs/`.

### MySQL image investigation — 2026-12-03

The baseline is Docker Official Image `mysql:8.4.13.1`, digest `sha256:8c233bad33d520a7aae1c1e619c3a9775f4a1ba2d463d692fada04ec7f40be00`. Trivy 0.71.1 and its refreshed vulnerability DB scanned the preserved baseline digest again on 2026-12-03. It records Linux/amd64, Oracle Linux 9.9, MySQL Server `8.4.13.1-1.el9`, MySQL Shell `8.4.10-1.el9`, and `gosu` built with Go 1.24.6. Counts are 2 critical, 42 high, 42 medium, 7 low, and 1 unknown. The older 2026-11-30 report had an older DB and missed nine SQLite findings. The current baseline JSON is ignored at `.harness/logs/mysql-baseline-currentdb.vulnerabilities.json`.

| Package and location | Installed | Critical/high findings | Trivy fixed version |
| --- | --- | --- | --- |
| Oracle Linux `sqlite-libs` | 3.34.1-11.el9_8 | CVE-2026-119371, CVE-2026-119372, CVE-2026-119373, CVE-2026-119375, CVE-2026-119376, CVE-2026-119378, CVE-2026-119379, CVE-2026-119586, CVE-2026-119591 (high) | 3.34.1-12.el9_9 |
| `certifi`, MySQL Shell Python 3.13 | 2026.2.25 | GHSA-6q48-6c7w-9gw2 (critical) | 2026.10.18 in this DB; certifi advisory recommends 2026.10.19 or later |
| `cryptography`, MySQL Shell Python 3.13 | 46.0.5 | CVE-2026-69247, CVE-2026-69249, GHSA-537c-gmf6-5ccf (high) | 50.0.0, 49.0.0, 48.0.1 respectively |
| `pyOpenSSL`, MySQL Shell Python 3.13 | 25.3.0 | CVE-2026-27459 (high) | 26.0.0 |
| `urllib3`, MySQL Shell Python 3.13 | 2.6.3 | CVE-2026-44431, CVE-2026-44432, CVE-2026-97687, CVE-2026-97689 (high) | 2.7.0 for the first two; 2.8.0 for the last two |
| Go standard library in `/usr/local/bin/gosu` | 1.24.6 | CVE-2025-68121 (critical); CVE-2025-61726, CVE-2025-61729, CVE-2026-111943, CVE-2026-25679, CVE-2026-27145, CVE-2026-32280, CVE-2026-32281, CVE-2026-32283, CVE-2026-33811, CVE-2026-33814, CVE-2026-33818, CVE-2026-39820, CVE-2026-39821, CVE-2026-39822, CVE-2026-39836, CVE-2026-42499, CVE-2026-42504, CVE-2026-56853, CVE-2026-56858, CVE-2026-56859, CVE-2026-56860, CVE-2026-56862, CVE-2026-78667, CVE-2026-78669, CVE-2026-97031 (high) | CVE-2025-68121: 1.24.13 / 1.25.7 / 1.26.0-rc.3; CVE-2025-61726: 1.24.12 / 1.25.6; CVE-2025-61729: 1.24.11 / 1.25.5; CVE-2026-111943: 1.26.10 / 1.27.3; CVE-2026-25679: 1.25.8 / 1.26.1; CVE-2026-27145 and CVE-2026-42504: 1.25.11 / 1.26.4; CVE-2026-32280/-32281/-32283: 1.25.9 / 1.26.2; CVE-2026-33811/-33814, CVE-2026-39820/-39836 and CVE-2026-42499: 1.25.10 / 1.26.3; CVE-2026-33818/-39821/-56853/-56858/-56859/-56860/-56862: 1.25.13 / 1.26.6 / 1.27.0-rc.3; CVE-2026-39822: 1.25.12 / 1.26.5 / 1.27.0-rc.2; CVE-2026-78667/-78669 and CVE-2026-97031: 1.26.9 / 1.27.2 |

The initial PR candidate had three medium findings in Oracle Linux `libmodulemd` 2.13.0-2.el9: `CVE-2026-92822`, `CVE-2026-92823` and `CVE-2026-92824`. They affect package metadata processing. The prior Go unknown-severity record for `golang.org/x/sys` 0.1.0 cleared after pinning 0.44.0.

### Final review of PR #4

The follow-up image installs Oracle Linux `libmodulemd` 2.13.0-3.el9_9 from the official Oracle Linux 9 BaseOS repository with RPM signature verification enabled. This version addresses the three medium findings above under Oracle advisory [ELSA-2026-106120](https://linux.oracle.com/errata/ELSA-2026-106120.html). The RPM inventory showed exactly the libmodulemd replacement and the removal of the optional MySQL Shell. Both base images resolve by digest. The gosu source matched the pinned upstream commit, the Go module cache passed `go mod verify`, and the build used the pinned compiler with module updates disabled at compilation.

The image entrypoint and command match the official base. The entrypoint file SHA-256 is `30f0e863cd9de49752045c01b2e4a4e3e065da48889d464a65ceeb4d69be4e5a` in both images. In an isolated startup, MySQL ran as PID 1 with real, effective, saved and filesystem UID 999. CI retains the same Trivy version, scanner, severity threshold and nonzero exit on any high or critical finding. See [image maintenance](../operations/MYSQL_IMAGE_MAINTENANCE.md) for rebuilding and updating the pins.

The complete Trivy 0.71.1 scan of the clean Linux/amd64 build reported zero findings across the Oracle Linux packages and the gosu binary. The local image index was `sha256:43764cd8d5a1608b2575e2041a39817cba15cc7575b5d6215dbe926d52f06956`. The result applies to the scanned runtime filesystem, architecture and vulnerability database snapshot. The inherited OCI layers are part of the upstream artifact history. Future builds require access to the pinned RPM and other sources documented in the maintenance procedure.

The nine `sqlite-libs` findings belong to the Oracle Linux base, not the MySQL server package. The Python findings are in MySQL Shell's bundled site-packages, not in the Spring application; exploitability depends on Shell functionality processing attacker-controlled TLS, certificates, cryptographic messages, or proxy traffic. The `gosu` binary is invoked by the official entrypoint when the container starts as root. The scan is not evidence that every vulnerable code path is reachable, but no finding was waived on that basis. Network isolation is defense in depth, not a disposition.

All 44 baseline findings have fixes listed by Trivy. The updated official `mysql:8.4.13.1` digest `sha256:dda33f32f0a2dce4cdbf3ffc3ea4db2a99d8f3fa4f22ad41986995f5b9fa46e5` supplies the patched Oracle Linux `sqlite-libs`, but retains vulnerable MySQL Shell Python packages and `gosu`. The tested FORM candidate is built from that official digest, removes the separately packaged MySQL Shell (the application and its operations scripts do not use `mysqlsh`), and rebuilds upstream `gosu` v1.20 commit `29b939aa5bd4dc588af765b8248f6e39150d2565` with official Go 1.27.4 image digest `sha256:ce59b41415e2524ae99926fe1f37ce48ba8c194dcbd2a56a65436cdcefa2bd34`. Its Go module lock step pins the Trivy-fixed `golang.org/x/sys` 0.44.0. MySQL Server remains 8.4.13.1; `mysqld`, `mysql`, `mysqldump`, the official entrypoint and its root-to-mysql privilege drop remain. The candidate scanner reports 0 critical/high and 3 medium. The medium findings remain documented for review before shared release.

The candidate passed the strict Trivy 0.71.1 HIGH/CRITICAL gate. Backend `mvn verify`/image build passed. The isolated recovery drill passed empty V1–V3 creation, in-place V4 upgrade, backup/restore to a separate database, normalized dump SHA-256 and data/audit integrity comparison; all 11 JUnit tests passed, including six MySQL integration tests. Compose health, HTTP security smoke, and 12 engineering HTTP scenarios passed. Hosted CI and PR review are still pending. No scanner severity, finding, or gate was suppressed. Sources: [Docker Official MySQL image documentation](https://github.com/docker-library/docs/blob/master/mysql/README.md), [Docker Official Image source](https://github.com/docker-library/mysql), [MySQL 8.4 release policy](https://dev.mysql.com/doc/refman/8.4/en/mysql-releases.html), [gosu 1.20 release](https://github.com/tianon/gosu/releases/tag/1.20), [Go release history](https://go.dev/doc/devel/release), [certifi advisory](https://github.com/advisories/GHSA-6q48-6c7w-9gw2), [cryptography advisory](https://github.com/advisories/GHSA-537c-gmf6-5ccf), and [urllib3 advisory](https://github.com/advisories/GHSA-8988-9cw3-xx77).
