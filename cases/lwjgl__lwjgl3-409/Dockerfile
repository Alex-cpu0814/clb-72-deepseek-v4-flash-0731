FROM docker.io/library/eclipse-temurin:8-jdk-jammy@sha256:d57e5d0e3e5dd4cabb74feccfdb36249a58c76a3354a33ee8737813df93b7e0d

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN printf '%s\n' \
    'Acquire::Retries "5";' \
    'APT::Install-Recommends "false";' \
    > /etc/apt/apt.conf.d/99-clb-downloads \
    && sed -i 's|http://|https://|g' /etc/apt/sources.list

RUN apt update && for attempt in 1 2 3 4; do \
    apt install -y \
    wget \
    git \
    ca-certificates \
    ant \
    file \
    g++ \
    gcc \
    libx11-dev \
    make \
    python3 \
    python-is-python3 \
    unzip \
    xz-utils && break; \
    test "$attempt" -lt 4 || exit 1; \
    done \
    && rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/opt/java/openjdk LANG=C.UTF-8 LC_ALL=C.UTF-8

ARG REPO_URL=https://github.com/LWJGL/lwjgl3.git
ARG BASE_COMMIT=427e278dc2402aca025cacd58a80eb4eaa8c4832
ARG INSTANCE_ID=lwjgl__lwjgl3-409

RUN <<'EOF_b1406053c7c0'
#!/bin/bash
set -euo pipefail
git --version
git init /testbed
cd /testbed
git remote add origin "$REPO_URL"
git fetch --no-tags --depth=1 origin "$BASE_COMMIT"
git checkout --detach FETCH_HEAD
git remote remove origin
base_epoch=$(git show -s --format=%ct "$BASE_COMMIT")
for tag in $(git tag -l); do if tag_epoch=$(git log -1 --format=%ct "refs/tags/$tag" -- 2>/dev/null) && [[ -n "$tag_epoch" && "$tag_epoch" -gt "$base_epoch" ]]; then git tag -d "$tag"; fi; done
git branch | grep -v '^\*' | xargs -r git branch -D || true
git reflog expire --expire=now --all
git gc --prune=now --aggressive
newer_commits=$(git rev-list --count --all --since="@$((base_epoch + 1))")
test "$newer_commits" -eq 0
git config core.autocrlf false
# Resolve dependencies for the historical Ant build before compiling native code.
sed -i 's#http://central.maven.org/maven2#https://repo1.maven.org/maven2#g' config/build-definitions.xml
C_INCLUDE_PATH=/testbed/modules/lwjgl/core/src/main/c/dyncall ant -Dbuild.type=release/3.2.1 -Dbuild.offline=false \
    -Dbinding.assimp=false -Dbinding.bgfx=false -Dbinding.egl=false \
    -Dbinding.glfw=false -Dbinding.jawt=false -Dbinding.jemalloc=false \
    -Dbinding.lmdb=false -Dbinding.lz4=false -Dbinding.nanovg=false \
    -Dbinding.nfd=false -Dbinding.nuklear=false -Dbinding.odbc=false \
    -Dbinding.openal=false -Dbinding.opencl=false -Dbinding.opengl=false \
    -Dbinding.opengles=false -Dbinding.openvr=false -Dbinding.par=false \
    -Dbinding.remotery=false -Dbinding.rpmalloc=false -Dbinding.sse=false \
    -Dbinding.stb=false -Dbinding.tinyexr=false -Dbinding.tinyfd=false \
    -Dbinding.tootle=false -Dbinding.vma=false -Dbinding.vulkan=false \
    -Dbinding.xxhash=false -Dbinding.yoga=false -Dbinding.zstd=false \
    compile-templates compile-native
mkdir -p bin/classes/test
javac -cp "bin/classes/lwjgl/core:bin/libs/java/jsr305.jar:bin/libs/java/testng.jar" \
    -d bin/classes/test modules/lwjgl/core/src/test/java/org/lwjgl/system/MemoryUtilTest.java
git checkout -- modules/lwjgl/core/src/generated config/build-definitions.xml

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
LABEL benchmark.instance_id="${INSTANCE_ID}" benchmark.base_commit="${BASE_COMMIT}" \
      org.opencontainers.image.source="https://github.com/LWJGL/lwjgl3"
