FROM public.ecr.aws/docker/library/python:3.6.15-buster@sha256:56ba32a1c5aa030914cc957f1c9fe58d9d462bdf89a1e5f2b4dbdda68085327e

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

# Debian Buster packages are served from the signed archive.
RUN printf '%s\n' \
    'deb [check-valid-until=no] https://archive.debian.org/debian buster main' \
    'deb [check-valid-until=no] https://archive.debian.org/debian-security buster/updates main' \
    > /etc/apt/sources.list

RUN apt update && apt install -y \
    wget \
    git \
    ca-certificates \
    build-essential \
    pkg-config \
    libcairo2-dev \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 PYTHONPATH=/testbed

RUN python -m pip install --no-cache-dir pip==21.3.1 setuptools==59.6.0 wheel==0.37.1 pytest==3.1.3 py==1.4.34 pytest-forked==1.0.2

ARG REPO_URL=https://github.com/pygobject/pycairo.git
ARG BASE_COMMIT=b780969870a9dd8b42b88c8317679e125b5e2aae
ARG INSTANCE_ID=pygobject__pycairo-57

RUN <<'EOF_b1406053c7c0'
#!/bin/bash
set -euo pipefail
git --version
git init /testbed
cd /testbed
git remote add origin "$REPO_URL"
git fetch --no-tags --depth=1 origin "$BASE_COMMIT"
git checkout --detach FETCH_HEAD
# Git 2.20.1 can fail during gc if origin/HEAD is left dangling.
if git symbolic-ref --quiet refs/remotes/origin/HEAD >/dev/null; then git symbolic-ref --delete refs/remotes/origin/HEAD; fi
git remote remove origin
base_epoch=$(git show -s --format=%ct "$BASE_COMMIT")
for tag in $(git tag -l); do if tag_epoch=$(git log -1 --format=%ct "refs/tags/$tag" -- 2>/dev/null) && [[ -n "$tag_epoch" && "$tag_epoch" -gt "$base_epoch" ]]; then git tag -d "$tag"; fi; done
git branch | grep -v '^\*' | xargs -r git branch -D || true
git reflog expire --expire=now --all
git gc --prune=now --aggressive
newer_commits=$(git rev-list --count --all --since="@$((base_epoch + 1))")
test "$newer_commits" -eq 0
git config core.autocrlf false
python setup.py build_ext --inplace --force
python -c 'import cairo, cairo._cairo as native; print(cairo.version, cairo.cairo_version_string(), native.__file__); assert cairo.version == "1.14.1"; assert native.__file__.startswith("/testbed/cairo/_cairo.")'
git checkout HEAD -- .
printf '%s\n' '/build/' '**/__pycache__/' '*.pyc' '*.so' '/cairo/config.h' '/pycairo.egg-info/' >> .git/info/exclude

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
