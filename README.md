# FORM backend

Java 21 and Spring Boot modular monolith for the FORM parts explorer. Run `mvn -B -ntp verify` to build and execute backend tests. Database migrations are under `src/main/resources/db/migration`.

This repository uses public GitHub hosting. Keep confidential corporate data, credentials, backups, and unauthorized industrial assets out of Git. High and critical runtime vulnerabilities block distribution. See `AGENTS.md` for contributor and Git identity rules.

## Render

The existing Render service builds the root Dockerfile from `main`. It uses
Render's `PORT` and should check `/actuator/health`. Set these variables in the
service's Environment page:

| Variable | Value |
| --- | --- |
| `FORM_DB_URL` | `jdbc:mysql://host:3306/database?sslMode=VERIFY_IDENTITY`, with the hostname and TLS settings from the MySQL provider. A `mysql://` URL with the same structure is also accepted. |
| `FORM_DB_USER` | Application account for the selected MySQL schema. Flyway runs migrations at startup. |
| `FORM_DB_PASSWORD` | Password for the application account. |
| `FORM_ACCESS_MODE` | `hosted-public` for the demo, `hosted-catalog` to require the reader password, or `closed` for health checks only. |
| `FORM_CATALOG_READER_PASSWORD` | Required for a working reader account in `hosted-catalog` mode. Use 32–64 characters from letters, digits, `+`, `/`, `=`, `_` and `-`. |

The Render default `hosted-public` allows unauthenticated catalog GET requests.
It filters out local-evaluation CAD metadata and keeps file downloads and admin
writes blocked. Use a database seeded with public demo data for this mode. The
Blueprint describes only the web service and accepts the existing MySQL connection settings.
