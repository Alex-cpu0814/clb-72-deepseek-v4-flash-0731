FROM public.ecr.aws/docker/library/python:3.8.20-bullseye@sha256:11da1db2f485e2560be9817f92932a29f68fefc332b0167e8c51ae308ee23337

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN sed -i '/bullseye-security/d; s|http://deb.debian.org|https://deb.debian.org|g' /etc/apt/sources.list && \
    printf '%s\n' 'Acquire::Retries "5";' 'APT::Update::Error-Mode "any";' > /etc/apt/apt.conf.d/80retries

RUN apt update && apt install -y --no-install-recommends \
    wget \
    git \
    ca-certificates \
    build-essential \
    libjpeg62-turbo-dev \
    zlib1g-dev \
    libfreetype6-dev \
    libopenjp2-7-dev \
    libtiff-dev \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 PYTHONPATH=/testbed/src MAX_CONCURRENCY=4

RUN python -m pip install --no-cache-dir pip==24.3.1 setuptools==68.2.2 wheel==0.42.0 \
    pytest==7.4.4 packaging==23.2 pluggy==1.3.0 iniconfig==2.0.0 exceptiongroup==1.2.2 tomli==2.0.1

RUN python -m pip install --no-cache-dir pytest-forked==1.6.0 py==1.11.0

ARG REPO_URL=https://github.com/python-pillow/Pillow.git
ARG BASE_COMMIT=d0612030a0ba7aed533e1f9115bbf4bd1019f48e
ARG INSTANCE_ID=python-pillow__pillow-5274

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
python setup.py build_ext --inplace --force
python -c 'import PIL; from PIL import _imaging, features; print(PIL.__version__, _imaging.__file__); assert _imaging.__file__.startswith("/testbed/src/PIL/"); assert all(features.check(name) for name in ("jpg", "zlib", "freetype2", "jpg_2000", "libtiff"))'
git checkout HEAD -- .
printf '%s\n' '/build/' '**/__pycache__/' '*.pyc' '*.so' '/src/Pillow.egg-info/' >> .git/info/exclude

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
