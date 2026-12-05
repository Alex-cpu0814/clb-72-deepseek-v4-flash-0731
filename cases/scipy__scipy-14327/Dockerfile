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
    PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 SCIPY_USE_PYTHRAN=0 \
    CFLAGS="-O0 -g0 -fsanitize=bounds -fno-sanitize-recover=bounds" \
    CXXFLAGS="-O0 -g0" FFLAGS="-O0 -g0" LDFLAGS="-fsanitize=bounds" \
    UBSAN_OPTIONS=halt_on_error=1:print_stacktrace=1

RUN python -m pip install --no-cache-dir pip==24.3.1 setuptools==59.6.0 wheel==0.42.0 && \
    python -m pip install --no-cache-dir numpy==1.19.5 Cython==0.29.36 pybind11==2.6.1 \
    pytest==7.4.4 pytest-forked==1.6.0 py==1.11.0 packaging==23.2 pluggy==1.3.0 \
    iniconfig==2.0.0 exceptiongroup==1.2.2 tomli==2.0.1

ARG REPO_URL=https://github.com/scipy/scipy.git
ARG BASE_COMMIT=018986cb0260881827c6ef33cd2d804f54e39c85
ARG INSTANCE_ID=scipy__scipy-14327

RUN <<'EOF_b1406053c7c0'
#!/bin/bash
set -euo pipefail
git --version
git init /testbed
cd /testbed
git remote add origin "$REPO_URL"
git fetch --no-tags --depth=1 origin "$BASE_COMMIT"
git checkout --detach FETCH_HEAD
git submodule update --init --depth=1 scipy/_lib/boost
test "$(git -C scipy/_lib/boost rev-parse HEAD)" = 2110ce20e59917b85b12059b3ddd8b133549f662
git -C scipy/_lib/boost remote remove origin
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
python -c 'import scipy, scipy.signal; from scipy.signal import sigtools; print(scipy.__version__, sigtools.__file__); assert sigtools.__file__.startswith("/testbed/scipy/signal/")'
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
