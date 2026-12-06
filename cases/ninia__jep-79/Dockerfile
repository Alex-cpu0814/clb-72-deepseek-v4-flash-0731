FROM centos:centos7.9.2009@sha256:dead07b4d8ed7e29e98de0f4504d87e8880d4347859d839686a31da35a3b532f

ENV TZ=Etc/UTC

ARG ANACONDA_VERSION=2.4.1
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN sed -i 's|^mirrorlist=|#mirrorlist=|g; s|^#baseurl=http://mirror.centos.org/centos/\$releasever/|baseurl=https://vault.centos.org/7.9.2009/|g' /etc/yum.repos.d/CentOS-Base.repo \
    && for attempt in 1 2 3; do \
         yum install -y bzip2 ca-certificates curl gcc gcc-c++ git java-1.8.0-openjdk-devel make patch tar which xz gzip && break; \
         test "$attempt" -lt 3 || exit 1; \
       done \
    && yum clean all \
    && rm -rf /var/cache/yum

RUN curl -fsSL --retry 3 "https://repo.anaconda.com/archive/Anaconda3-${ANACONDA_VERSION}-Linux-x86_64.sh" -o /tmp/anaconda.sh \
    && bash /tmp/anaconda.sh -b -p /opt/anaconda3 \
    && rm -f /tmp/anaconda.sh

ENV JAVA_HOME=/usr/lib/jvm/java-1.8.0-openjdk
ENV PATH=/opt/anaconda3/bin:${JAVA_HOME}/bin:${PATH}
ENV LD_LIBRARY_PATH=/opt/anaconda3/lib:${JAVA_HOME}/jre/lib/amd64/server
ENV LC_ALL=C.UTF-8 LANG=C.UTF-8

ARG REPO_URL=https://github.com/ninia/jep.git
ARG BASE_COMMIT=9eeb14c4c8b2d0e49feece90a6e330826b49c7dd
ARG INSTANCE_ID=ninia__jep-79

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
test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
