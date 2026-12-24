# Offline test image for rattle-arcade.
# Build: docker build -f .oss-scanner/Dockerfile -t oss-rattle-arcade .
# Test:  docker run --rm --network none oss-rattle-arcade sh -c './build.sh mac && python3 check.py mac'
#
# The mac target (rustc 1.92 on annotation-stripped copies) is the test suite
# that runs offline. The image also carries the pinned upstream Rattle source
# tree as RATTLE_HOME. The native compiler itself needs Linux x86-64 with AVX2
# and either a multi-hour bootstrap or a trusted prebuilt binary; pass one with
#   --platform linux/amd64 --build-arg RATTLE_BINARY_URL=https://...
# and it is installed only if its SHA-256 equals RATTLE_SHA256.
FROM rust:1.92.0-slim-bookworm@sha256:f1f73538ebe623fd3673a35aff3df358ae1084c64c55646516e5b17b321b6c9b
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git python3 \
 && rm -rf /var/lib/apt/lists/*
# Same pins as asdat/setup-rattle.
ARG RATTLE_REV=3237c1496bb7566637d2bacf51c67d8c984d4e56
ARG RATTLE_SHA256=f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0
ARG RATTLE_BINARY_URL=
RUN git init -q /opt/rattle \
 && git -C /opt/rattle fetch -q --depth=1 https://github.com/anthropics/rattle.git "$RATTLE_REV" \
 && git -C /opt/rattle checkout -q --detach FETCH_HEAD \
 && test "$(git -C /opt/rattle rev-parse HEAD)" = "$RATTLE_REV" \
 && if [ -n "$RATTLE_BINARY_URL" ]; then \
      curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' -o /tmp/rattle -- "$RATTLE_BINARY_URL" \
      && echo "$RATTLE_SHA256  /tmp/rattle" | sha256sum -c - \
      && install -D -m 755 /tmp/rattle /opt/rattle/rattle/build/rattle && rm /tmp/rattle; \
    fi
ENV RATTLE_HOME=/opt/rattle/rattle
WORKDIR /src
COPY . .
RUN ./build.sh mac && python3 check.py mac
CMD ["sh", "-c", "./build.sh mac && python3 check.py mac"]
