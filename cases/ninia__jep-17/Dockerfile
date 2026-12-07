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

ENV JAVA_HOME=/opt/java/openjdk LANG=C.UTF-8 LC_ALL=C.UTF-8
ENV PATH=/opt/python-3.4.10/bin:${JAVA_HOME}/bin:${PATH}
ENV LD_LIBRARY_PATH=/opt/python-3.4.10/lib

RUN curl -fsSL https://www.python.org/ftp/python/3.4.10/Python-3.4.10.tgz -o /tmp/Python-3.4.10.tgz \
    && echo '217757699249ab432571b381386d441e12b433100ab5f908051fcb7cced2539d  /tmp/Python-3.4.10.tgz' | sha256sum -c - \
    && mkdir -p /tmp/python-src \
    && tar -xzf /tmp/Python-3.4.10.tgz -C /tmp/python-src --strip-components=1 \
    && (cd /tmp/python-src && ./configure --prefix=/opt/python-3.4.10 --enable-shared && make -j"$(nproc)" && make install) \
    && echo /opt/python-3.4.10/lib > /etc/ld.so.conf.d/python-3.4.10.conf \
    && ldconfig \
    && ln -sf /opt/python-3.4.10/bin/python3.4 /usr/local/bin/python \
    && ln -sf /opt/python-3.4.10/bin/python3.4 /usr/local/bin/python3 \
    && rm -rf /tmp/Python-3.4.10.tgz /tmp/python-src

ARG REPO_URL=https://github.com/ninia/jep.git
ARG BASE_COMMIT=b1ab138dd6d492c7547e24d0b117aeafb112613d
ARG INSTANCE_ID=ninia__jep-17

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
test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
