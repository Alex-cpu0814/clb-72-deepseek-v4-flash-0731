FROM public.ecr.aws/docker/library/python:3.8.20-bullseye@sha256:11da1db2f485e2560be9817f92932a29f68fefc332b0167e8c51ae308ee23337

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN sed -i '/bullseye-security/d; s|http://deb.debian.org|https://deb.debian.org|g' /etc/apt/sources.list && \
    printf '%s\n' 'Acquire::Retries "5";' 'APT::Update::Error-Mode "any";' > /etc/apt/apt.conf.d/80retries

RUN apt update && apt install -y --no-install-recommends --allow-downgrades \
    wget \
    git \
    ca-certificates \
    build-essential \
    libudev1=247.3-7+deb11u5 \
    libudev-dev=247.3-7+deb11u5 \
    libsdl2-2.0-0=2.0.14+dfsg2-3+deb11u1 \
    libsdl2-dev=2.0.14+dfsg2-3+deb11u1 \
    libsdl2-image-dev \
    libsdl2-mixer-dev \
    libsdl2-ttf-dev \
    libfreetype6-dev \
    libportmidi-dev \
    xvfb \
    xauth \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 PYTHONPATH=/testbed/build/local SDL_VIDEODRIVER=x11 SDL_AUDIODRIVER=dummy PYGAME_HIDE_SUPPORT_PROMPT=1

RUN python -m pip install --no-cache-dir pip==24.3.1 setuptools==68.2.2 wheel==0.42.0

ARG REPO_URL=https://github.com/pygame/pygame.git
ARG BASE_COMMIT=71c90cdb76cd8b12a0969f5d6314315bd0223c28
ARG INSTANCE_ID=pygame__pygame-702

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
python setup.py -auto -sdl2 -config
python setup.py build --build-lib /testbed/build/local --build-temp /testbed/build/temp --force
cp src_py/freesansbold.ttf /testbed/build/local/pygame/freesansbold.ttf
python -c 'import pygame, pygame._freetype; print(pygame.version.ver, pygame.get_sdl_version()); assert pygame.version.ver == "1.9.5.dev0"; assert pygame._freetype.__file__.startswith("/testbed/build/local/pygame/")'
git checkout HEAD -- .

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
