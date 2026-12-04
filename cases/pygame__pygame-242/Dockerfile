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
    libsdl1.2debian=1.2.15+dfsg2-6 \
    libsdl1.2-dev=1.2.15+dfsg2-6 \
    libsdl-image1.2-dev=1.2.12-12 \
    libsdl-mixer1.2-dev=1.2.12-16+b1 \
    libsdl-ttf2.0-dev=2.0.11-6 \
    libsmpeg-dev=0.4.5+cvs20030824-9 \
    libfreetype6-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 PYTHONPATH=/testbed/build/local SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy PYGAME_HIDE_SUPPORT_PROMPT=1

RUN python -m pip install --no-cache-dir pip==24.3.1 setuptools==68.2.2 wheel==0.42.0

RUN printf '%s\n' '#!/bin/sh' 'case "$1" in' \
    '  --ftversion) exec pkg-config --modversion freetype2 ;;' \
    '  --cflags|--libs) exec pkg-config "$1" freetype2 ;;' \
    '  *) exit 2 ;;' 'esac' > /usr/local/bin/freetype-config && chmod 755 /usr/local/bin/freetype-config

ARG REPO_URL=https://github.com/pygame/pygame.git
ARG BASE_COMMIT=6e5ca4a046fde6c21b0386281e25a83b3c8f9ba3
ARG INSTANCE_ID=pygame__pygame-242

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
python config.py -auto
python setup.py build --build-lib /testbed/build/local --build-temp /testbed/build/temp --force
cp lib/freesansbold.ttf /testbed/build/local/pygame/freesansbold.ttf
python -c 'import pygame, pygame._freetype; print(pygame.version.ver, pygame.get_sdl_version()); assert pygame.version.ver == "1.9.2a0"; assert pygame._freetype.__file__.startswith("/testbed/build/local/pygame/")'
git checkout HEAD -- .
printf '%s\n' '/build/' '/Setup' '**/__pycache__/' '*.pyc' '/lib/version.py' '/pygame.egg-info/' >> .git/info/exclude

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
