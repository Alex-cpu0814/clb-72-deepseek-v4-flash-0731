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
    curl \
    file \
    g++ \
    gcc \
    make \
    patch \
    tar \
    xz-utils \
    zlib1g-dev \
    libbz2-dev \
    libffi-dev \
    liblzma-dev \
    libncurses5-dev \
    libreadline-dev \
    libsqlite3-dev \
    libssl-dev \
    tk-dev \
    uuid-dev && break; \
    test "$attempt" -lt 4 || exit 1; \
    done \
    && rm -rf /var/lib/apt/lists/*

ENV PATH=/opt/python-2.7.18/bin:${PATH}
ENV LANG=C.UTF-8 LC_ALL=C.UTF-8

ARG REPO_URL=https://github.com/ninia/jep.git
ARG BASE_COMMIT=bbf96b5cbb83fe9e4edef71d410d29460084d5fc
ARG INSTANCE_ID=ninia__jep-9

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
curl --retry 3 -fsSL https://www.python.org/ftp/python/2.7.18/Python-2.7.18.tgz -o /tmp/Python-2.7.18.tgz
echo 'da3080e3b488f648a3d7a4560ddee895284c3380b11d6de75edb986526b9a814  /tmp/Python-2.7.18.tgz' | sha256sum -c -
mkdir -p /tmp/python-src
tar -xzf /tmp/Python-2.7.18.tgz -C /tmp/python-src --strip-components=1
(
    cd /tmp/python-src
    ./configure --prefix=/opt/python-2.7.18 --enable-shared
    make -j"$(nproc)"
    make install
)
echo /opt/python-2.7.18/lib > /etc/ld.so.conf.d/python-2.7.18.conf
ldconfig
ln -sf /opt/python-2.7.18/bin/python2.7 /usr/local/bin/python
python -m ensurepip

numpy_wheel=numpy-1.16.6-cp27-cp27m-manylinux1_x86_64.whl
curl --retry 3 -fsSL "https://files.pythonhosted.org/packages/be/2d/435fa0231f29a6ee34178be7a66910ac0b2c7badd9c36bffc0d0cf327fce/$numpy_wheel" -o "/tmp/$numpy_wheel"
printf 'd3c5377c6122de876e695937ef41ffee5d2831154c5e4856481b93406cdfeecb  /tmp/%s\n' "$numpy_wheel" | sha256sum -c -
python -m pip install --no-cache-dir --no-index --no-deps "/tmp/$numpy_wheel"
ln -s "$(python -c 'import numpy; print(numpy.get_include())')/numpy" /usr/local/include/numpy
rm -rf /tmp/Python-2.7.18.tgz /tmp/python-src "/tmp/$numpy_wheel"

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
