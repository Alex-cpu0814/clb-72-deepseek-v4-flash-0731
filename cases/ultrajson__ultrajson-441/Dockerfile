FROM public.ecr.aws/docker/library/python:3.8.20-bullseye@sha256:11da1db2f485e2560be9817f92932a29f68fefc332b0167e8c51ae308ee23337

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN sed -i '/bullseye-security/d; s|http://deb.debian.org|https://deb.debian.org|g' /etc/apt/sources.list && \
    printf '%s\n' 'Acquire::Retries "5";' 'APT::Update::Error-Mode "any";' > /etc/apt/apt.conf.d/80retries

RUN apt update && apt install -y --no-install-recommends --no-upgrade \
    wget \
    git \
    ca-certificates \
    gcc=4:10.2.1-1 \
    g++=4:10.2.1-1 \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 LANG=C.UTF-8 PYTHONPATH=/testbed

RUN python -m pip install --no-cache-dir --timeout 60 --retries 5 \
    pip==24.3.1 setuptools==68.2.2 wheel==0.42.0 setuptools_scm==6.4.2 \
    pytest==7.4.4 packaging==23.2 pluggy==1.3.0 iniconfig==2.0.0 \
    exceptiongroup==1.2.2 tomli==2.0.1

ARG REPO_URL=https://github.com/ultrajson/ultrajson.git
ARG BASE_COMMIT=f26f9679f1b9d7fa2d0488e1e7b1256d9391a85f
ARG INSTANCE_ID=ultrajson__ultrajson-441

RUN <<'EOF_b1406053c7c0'
#!/bin/bash
set -euo pipefail
git --version
git clone -o origin --single-branch "$REPO_URL" /testbed
cd /testbed
git reset --hard "$BASE_COMMIT"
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
test "$(git rev-parse 4.0.1)" = "0b5b6358893a4b593c2f977f67f1f7cce0dce0ec"
test "$(git rev-list --count 4.0.1..HEAD)" = "3"
python setup.py build_ext -i --force
python -c 'import ujson; print(ujson.__version__, ujson.__file__); assert ujson.__version__ == "4.0.2.dev3"; assert ujson.__file__.startswith("/testbed/ujson.")'
git restore --source=HEAD --worktree -- .

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
