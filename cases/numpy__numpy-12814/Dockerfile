FROM ubuntu:20.04@sha256:8feb4d8ca5354def3d8fce243717141ce31e2c428701f6682bd2fafe15388214

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN apt update && apt install -y \
    wget \
    git \
    ca-certificates \
    build-essential \
    gfortran \
    libopenblas-dev \
    pkg-config \
    python3.8-dbg \
    python3.8-dev \
    python3-pip \
    python3-setuptools \
    && rm -rf /var/lib/apt/lists/*

ENV OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8

RUN python3.8-dbg -m pip install --no-cache-dir \
    pip==24.0 setuptools==59.8.0 wheel==0.41.3 \
    Cython==0.29.36 hypothesis==5.14.0 pytz==2020.1 \
    pytest==5.4.2 pytest-env==0.6.2 pytest-leaks==0.3.1

ARG REPO_URL=https://github.com/numpy/numpy.git
ARG BASE_COMMIT=70b773e4015b4fbb61bc1f7bdffc9cc789d58e94
ARG INSTANCE_ID=numpy__numpy-12814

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
python3.8-dbg runtests.py -j 4 --build-only

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
RUN python3.8-dbg -m pip install --no-cache-dir pytest-forked==1.3.0
