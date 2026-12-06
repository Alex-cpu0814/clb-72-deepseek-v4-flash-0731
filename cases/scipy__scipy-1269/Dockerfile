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
    gfortran \
    libopenblas-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

ENV OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 NPY_NUM_BUILD_JOBS=4 \
    PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 \
    CFLAGS="-O0 -g0" CXXFLAGS="-O0 -g0" FFLAGS="-O0 -g0 -fallow-argument-mismatch -fPIC"

RUN python -m pip install --no-cache-dir --timeout 60 --retries 5 \
    pip==24.3.1 setuptools==59.6.0 wheel==0.42.0 && \
    python -m pip install --no-cache-dir --timeout 60 --retries 5 \
    numpy==1.17.5 Cython==0.29.36 pybind11==2.6.1 \
    pytest==3.10.1 pluggy==0.13.1 pytest-env==0.6.2 \
    nose==1.3.7 py==1.11.0 pytest-forked==1.6.0

ARG REPO_URL=https://github.com/scipy/scipy.git
ARG BASE_COMMIT=bf05e8d3412e2d96ab6735b6935e2a65f2620c30
ARG INSTANCE_ID=scipy__scipy-1269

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
(python setup.py build_ext --inplace -j 4 &&
    sed -i '/from numpy\._import_tools import PackageLoader/,/pkgload(verbose=SCIPY_IMPORT_VERBOSE,postpone=True)/d' build/py3k/scipy/__init__.py)
(cd build/py3k && python -c 'import scipy; from scipy.ndimage import _nd_image; print(scipy.__version__, _nd_image.__file__); assert _nd_image.__file__.startswith("/testbed/build/py3k/scipy/ndimage/")')
git checkout HEAD -- .
printf '%s\n' '/build/' '**/__pycache__/' '*.pyc' '*.so' '/scipy.egg-info/' >> .git/info/exclude

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
