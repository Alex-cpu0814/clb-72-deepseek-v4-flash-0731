FROM public.ecr.aws/docker/library/python:3.8.20-bullseye@sha256:11da1db2f485e2560be9817f92932a29f68fefc332b0167e8c51ae308ee23337

ENV TZ=Etc/UTC

ENV PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 PYTHONPATH=/testbed/src:/testbed

ARG REPO_URL=https://github.com/sergey-dryabzhinsky/python-zstd.git
ARG BASE_COMMIT=5af438e6ad8e91615aac05c0ad5affc6d7161b2f
ARG INSTANCE_ID=sergey-dryabzhinsky__python-zstd-26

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
git submodule update --init --depth 1
git -C zstd remote remove origin
python setup.py build_ext --inplace --force
python -c 'import os, zstd; print(zstd.version(), zstd.ZSTD_version(), zstd.__file__); assert os.path.abspath(zstd.__file__).startswith("/testbed/")'
git checkout HEAD -- .
printf '%s\n' '/build/' '**/__pycache__/' '*.pyc' '*.so' '/zstd.egg-info/' >> .git/info/exclude

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
