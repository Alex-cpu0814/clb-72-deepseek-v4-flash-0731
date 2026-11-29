FROM mcr.microsoft.com/devcontainers/base:bookworm@sha256:3aacff4130e6cf04709f9cab1d7a6d3e1cc4bff6202bc61611831a18d3755673

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN printf '%s\n' \
    'Acquire::Retries "5";' \
    'APT::Install-Recommends "false";' \
    > /etc/apt/apt.conf.d/99-clb-downloads \
    && sed -i 's|http://deb.debian.org/|https://deb.debian.org/|g' /etc/apt/sources.list.d/debian.sources

RUN apt update && for attempt in 1 2 3 4; do \
    apt install -y \
    wget \
    git \
    ca-certificates \
    cmake \
    curl \
    default-jdk-headless \
    g++-multilib \
    gcc-multilib \
    make \
    python3 \
    python-is-python3 && break; \
    test "$attempt" -lt 4 || exit 1; \
    done \
    && rm -rf /var/lib/apt/lists/*

ENV LANG=C.UTF-8 LC_ALL=C.UTF-8

ARG REPO_URL=https://github.com/uclouvain/openjpeg.git
ARG BASE_COMMIT=4f5ec07c315872bdee0885be085ebf57cede2db9
ARG INSTANCE_ID=uclouvain__openjpeg-579

RUN <<'EOF_b1406053c7c0'
#!/bin/bash
set -euo pipefail
git --version
git clone -o origin --single-branch "$REPO_URL" /testbed
cd /testbed
git reset --hard "$BASE_COMMIT"
git remote remove origin
base_epoch=$(git show -s --format=%ct "$BASE_COMMIT")
for tag in $(git tag -l); do if tag_epoch=$(git log -1 --format=%ct "refs/tags/$tag" -- 2>/dev/null) && [[ -n "$tag_epoch" && "$tag_epoch" -gt "$base_epoch" ]]; then git tag -d "$tag"; fi; done
git branch | grep -v '^\*' | xargs -r git branch -D || true
git reflog expire --expire=now --all
git gc --prune=now --aggressive
newer_commits=$(git rev-list --count --all --since="@$((base_epoch + 1))")
test "$newer_commits" -eq 0
git config core.autocrlf false
mkdir -p /opt/openjpeg-data/input/nonregression
touch /opt/openjpeg-data/README-OPJ-Data
curl --fail --location --retry 3 \
    https://raw.githubusercontent.com/uclouvain/openjpeg-data/68b30b7f390b852106fb5ee2cf1dbc8628a2feaf/input/nonregression/issue571.tif \
    --output /opt/openjpeg-data/input/nonregression/issue571.tif
echo '1c9dcd1801aac971759da985661bf074beb4c3a19c6ac4dbd8a0775f7f018e44  /opt/openjpeg-data/input/nonregression/issue571.tif' | sha256sum -c -

cmake -S /testbed -B /opt/openjpeg-build \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_FLAGS=-m32 \
    -DCMAKE_EXE_LINKER_FLAGS=-m32 -DCMAKE_SHARED_LINKER_FLAGS=-m32 \
    -DBUILD_SHARED_LIBS=OFF -DBUILD_CODEC=ON -DBUILD_THIRDPARTY=ON \
    -DBUILD_TESTING=ON -DOPJ_DATA_ROOT=/opt/openjpeg-data
cmake --build /opt/openjpeg-build --parallel "$(nproc)"

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
