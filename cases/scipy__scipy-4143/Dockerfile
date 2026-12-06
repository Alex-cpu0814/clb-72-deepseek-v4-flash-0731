FROM public.ecr.aws/docker/library/python:3.6.15-buster@sha256:56ba32a1c5aa030914cc957f1c9fe58d9d462bdf89a1e5f2b4dbdda68085327e

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

# Debian Buster packages are served from the signed archive.
RUN printf '%s\n' \
    'deb [check-valid-until=no] https://archive.debian.org/debian buster main' \
    'deb [check-valid-until=no] https://archive.debian.org/debian-security buster/updates main' \
    > /etc/apt/sources.list

RUN apt update && apt install -y --no-install-recommends \
    wget \
    git \
    ca-certificates \
    build-essential \
    gfortran \
    libopenblas-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

ENV OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 NPY_NUM_BUILD_JOBS=4 \
    PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 \
    CFLAGS="-O0 -g0" CXXFLAGS="-O0 -g0" FFLAGS="-O0 -g0 -fPIC"

RUN python -m pip install --no-cache-dir --timeout 60 --retries 5 \
    pip==21.3.1 setuptools==59.6.0 wheel==0.37.1 && \
    python -m pip install --no-cache-dir --timeout 60 --retries 5 \
    numpy==1.17.5 pytest==3.10.1 pluggy==0.13.1 py==1.11.0 \
    pytest-env==0.6.2 pytest-forked==1.4.0 nose==1.3.7 \
    attrs==22.2.0 more-itertools==8.14.0 atomicwrites==1.4.1 six==1.16.0

# The historical Cython compiler must run in its pure-Python mode on Python 3.6.
RUN python -m pip install --no-cache-dir --timeout 60 --retries 5 --no-binary=Cython \
    --global-option=--no-cython-compile Cython==0.21.2 && \
    python -c 'import Cython.Compiler.FlowControl as f; assert f.__file__.endswith(".py"); print(f.__file__)'

ARG REPO_URL=https://github.com/scipy/scipy.git
ARG BASE_COMMIT=fc6b387bc0c51b5b252712584580b4f0975498fb
ARG INSTANCE_ID=scipy__scipy-4143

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
python setup.py build_ext --inplace -j 4
python -c 'import scipy; from scipy.ndimage import _nd_image; print(scipy.__version__, _nd_image.__file__); assert _nd_image.__file__.startswith("/testbed/scipy/ndimage/")'
git checkout HEAD -- .
rm -f scipy/integrate/_dop-f2pywrappers.f scipy/integrate/lsoda-f2pywrappers.f scipy/integrate/vode-f2pywrappers.f
printf '%s\n' '/build/' '**/__pycache__/' '*.pyc' '*.so' '/scipy.egg-info/' >> .git/info/exclude

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
