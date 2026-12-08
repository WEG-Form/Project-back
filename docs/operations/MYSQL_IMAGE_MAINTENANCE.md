# FORM MySQL image maintenance

Use `mysql/Dockerfile` as the source of truth for local Compose and Backend CI. The recipe inherits the Docker Official MySQL image, including its entrypoint, and replaces the gosu binary with a build from the upstream release source. The build uses pinned image digests, a checked gosu commit, public Go module checksums, and a specific signed Oracle Linux RPM.

## Update the inputs

1. Select a supported Docker Official MySQL 8.4 release. Review its server release notes and the Docker image source, including the entrypoint, operating system and data directory. Resolve the image index digest and record the platform manifest used for testing. Review MySQL's upgrade and rollback rules before selecting a different server version.
2. Check the fixed RPMs for the selected Oracle Linux base. Select the exact package version from the applicable Oracle erratum. Keep repository GPG verification enabled. Remove the explicit libmodulemd installation when the new pinned base already contains an equal or newer verified fix.
3. Confirm the gosu version and full source commit against the [upstream release](https://github.com/tianon/gosu/releases). Select a patched Docker Official Go builder by digest, review the upstream module versions and adjust the explicit `golang.org/x/sys` pin if needed. Keep Go checksum validation on and review the binary's build information.

## Verify the candidate

Build on a clean Docker host with access to the official registries, GitHub, the public Go module services and Oracle Linux BaseOS. From the backend checkout:

```sh
docker build --pull --no-cache -f mysql/Dockerfile -t form-mysql:review .
docker image inspect form-mysql:review
```

Record the base digests, platform, installed RPM versions, derived image digest and gosu checksum. The same inputs are required for a repeatable build. OCI timestamps and provenance can differ between builds. If Oracle retires the selected RPM from BaseOS Latest, use a reviewed pinned base containing the fix or an approved immutable mirror of the original signed RPM.

Scan the exact resulting image with the CI version of Trivy. Keep the zero HIGH/CRITICAL gate and review any other findings. Compare the entrypoint and default command with the official base. Verify that MySQL becomes healthy and PID 1 runs as the mysql account. Run the backend verification, HTTP checks and isolated recovery drill described in [Backup and recovery](BACKUP_AND_RECOVERY.md). Test both an empty database and an existing disposable volume. Record the checks on the PR and on main. Use an approved backup and recovery plan before replacing an operational volume.
