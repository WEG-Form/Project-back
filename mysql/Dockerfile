ARG MYSQL_BASE_IMAGE=mysql:8.4.13.1@sha256:dda33f32f0a2dce4cdbf3ffc3ea4db2a99d8f3fa4f22ad41986995f5b9fa46e5
ARG GOSU_BUILDER_IMAGE=golang:1.27.4-bookworm@sha256:ce59b41415e2524ae99926fe1f37ce48ba8c194dcbd2a56a65436cdcefa2bd34

FROM --platform=$BUILDPLATFORM ${GOSU_BUILDER_IMAGE} AS gosu-build
ARG TARGETOS
ARG TARGETARCH
ENV GOTOOLCHAIN=local
RUN git clone --depth 1 --branch 1.20 https://github.com/tianon/gosu.git /src \
    && cd /src \
    && test "$(git rev-parse HEAD)" = 29b939aa5bd4dc588af765b8248f6e39150d2565 \
    && go mod edit -require=golang.org/x/sys@v0.44.0 \
    && go mod tidy \
    && go mod verify \
    && CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -mod=readonly -trimpath -o /out/gosu .

FROM ${MYSQL_BASE_IMAGE}
COPY --from=gosu-build /out/gosu /usr/local/bin/gosu
# MySQL Shell is a separate administrative client and is not used by FORM.
# ELSA-2026-109348 provides the fixed zstd packages for Oracle Linux 9.
RUN microdnf remove -y mysql-shell \
    && microdnf --disablerepo='*' --enablerepo=ol9_baseos_latest \
        --setopt=ol9_baseos_latest.gpgcheck=1 install -y \
        libmodulemd-2.13.0-3.el9_9 libzstd-1.5.5-1.el9_9.1 zstd-1.5.5-1.el9_9.1 \
    && test "$(rpm -q --qf '%{VERSION}-%{RELEASE}' libmodulemd)" = 2.13.0-3.el9_9 \
    && test "$(rpm -q --qf '%{VERSION}-%{RELEASE}' libzstd)" = 1.5.5-1.el9_9.1 \
    && test "$(rpm -q --qf '%{VERSION}-%{RELEASE}' zstd)" = 1.5.5-1.el9_9.1 \
    && microdnf clean all \
    && test ! -e /usr/bin/mysqlsh
