FROM public.ecr.aws/docker/library/python:3.8.20-bullseye@sha256:11da1db2f485e2560be9817f92932a29f68fefc332b0167e8c51ae308ee23337

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN sed -i '/bullseye-security/d; s|http://deb.debian.org|https://deb.debian.org|g' /etc/apt/sources.list && \
    printf '%s\n' 'Acquire::Retries "5";' 'APT::Update::Error-Mode "any";' > /etc/apt/apt.conf.d/80retries

RUN apt update && apt install -y --no-install-recommends --no-upgrade \
    wget \
    git \
    ca-certificates \
    build-essential \
    libgsl-dev=2.6+dfsg-2 \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 \
    PYTHONPATH=/testbed/python LC_ALL=C.UTF-8 LANG=C.UTF-8

RUN python -m pip install --no-cache-dir --timeout 60 --retries 5 \
    pip==24.3.1 setuptools==59.6.0 wheel==0.42.0 && \
    python -m pip install --no-cache-dir --timeout 60 --retries 5 \
    numpy==1.19.5 h5py==2.10.0 attrs==20.3.0 jsonschema==3.2.0 \
    svgwrite==1.4.3 networkx==2.5.1 decorator==4.4.2 \
    pytest==7.4.4 packaging==23.2 pluggy==1.3.0 iniconfig==2.0.0 \
    exceptiongroup==1.2.2 tomli==2.0.1 six==1.17.0 pyrsistent==0.20.0 && \
    python -m pip install --no-cache-dir --timeout 60 --retries 5 --no-deps --no-build-isolation \
    kastore==0.2.2 msprime==0.7.4

ARG REPO_URL=https://github.com/tskit-dev/tskit.git
ARG BASE_COMMIT=eb8b4aebe42f39f7e536a603e8cd25d9cf104e22
ARG INSTANCE_ID=tskit-dev__tskit-637

RUN <<'EOF_b1406053c7c0'
#!/bin/bash
set -euo pipefail
git --version
git init /testbed
cd /testbed
git remote add origin "$REPO_URL"
git fetch --no-tags --depth=1 origin "$BASE_COMMIT"
git checkout --detach FETCH_HEAD
git submodule update --init --depth=1 c/subprojects/full-projects/kastore
test "$(git -C c/subprojects/full-projects/kastore rev-parse HEAD)" = "67c5a6af4b85ea263e5cab854d94b691949e88ae"
git -C c/subprojects/full-projects/kastore remote remove origin
git remote remove origin
base_epoch=$(git show -s --format=%ct "$BASE_COMMIT")
for tag in $(git tag -l); do if tag_epoch=$(git log -1 --format=%ct "refs/tags/$tag" -- 2>/dev/null) && [[ -n "$tag_epoch" && "$tag_epoch" -gt "$base_epoch" ]]; then git tag -d "$tag"; fi; done
git branch | grep -v '^\*' | xargs -r git branch -D || true
git reflog expire --expire=now --all
git gc --prune=now --aggressive
newer_commits=$(git rev-list --count --all --since="@$((base_epoch + 1))")
test "$newer_commits" -eq 0
git config core.autocrlf false
printf '%s\n' 'python/build/' 'python/*.so' '**/__pycache__/' '.pytest_cache/' >> .git/info/exclude
(cd python && python setup.py build_ext --inplace)
python -c 'import tskit, msprime, _tskit; print(tskit.__version__, msprime.__version__); msprime.simulate(2, random_seed=1)'

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
