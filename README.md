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
| `FORM_CATALOG_READER_PASSWORD` | A generated 32–64 character access password for `form-reader`. Its alphabet is letters, digits, `+`, `/`, `=`, `_` and `-`. |

Render opens authenticated catalog reads when the reader password is set.
Use `FORM_ACCESS_MODE=closed` to close the catalog. The Blueprint describes
only the web service and accepts the existing MySQL connection settings.
