FROM docker.io/library/maven:3.9.9-eclipse-temurin-17-focal@sha256:45ddc84a2e7f75ab7faf290085a0292dd8adc5e7674a89231f6a879b60f4358d

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN printf '%s\n' \
    'Acquire::Retries "5";' \
    'APT::Install-Recommends "false";' \
    > /etc/apt/apt.conf.d/99-clb-downloads \
    && sed -Ei 's#http://(archive\.ubuntu\.com|security\.ubuntu\.com)/ubuntu#https://mirrors.aliyun.com/ubuntu#g' /etc/apt/sources.list

RUN apt update && apt install -y \
    wget \
    git \
    ca-certificates \
    build-essential \
    clang \
    && rm -rf /var/lib/apt/lists/*

ENV LANG=C.UTF-8 LC_ALL=C.UTF-8

RUN <<'EOF_b1406053c7c0'
#!/bin/bash
set -euo pipefail
# Base references 1.6.4-SNAPSHOT. Build its parent from the corresponding upstream revision.
git clone --quiet https://github.com/kohlschutter/kohlschutter-parent.git /tmp/kohlschutter-parent
git -C /tmp/kohlschutter-parent checkout --quiet --detach 32f6bf05c8eb14c33159c0f9fea3451dc3b20468
mvn -B -ntp -f /tmp/kohlschutter-parent/pom.xml -Dretrolambda=false -Dignorant -DskipTests install
rm -rf /tmp/kohlschutter-parent
EOF_b1406053c7c0

ARG REPO_URL=https://github.com/kohlschutter/junixsocket.git
ARG BASE_COMMIT=71a134bce58a22fb17a7a14f00799196c0c71a60
ARG INSTANCE_ID=kohlschutter__junixsocket-140

RUN <<'EOF_b1406053c7c0'
#!/bin/bash
set -euo pipefail
git --version
git clone -o origin --single-branch "$REPO_URL" /testbed
cd /testbed
git reset --hard "$BASE_COMMIT"
# Git 2.25.1 can fail during gc if origin/HEAD is left dangling.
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
git clone --quiet --shared /testbed /tmp/dependency-warmup
(
    cd /tmp/dependency-warmup
    mvn -B -ntp -Dretrolambda=false -Dignorant \
        -pl junixsocket-native-common,junixsocket-native-custom -am -DskipTests clean install
    mvn -B -ntp -Dretrolambda=false -pl junixsocket-common test \
        '-Dtest=org.newsclub.net.unix.domain.SocketAddressTest#testPort'
)
rm -rf /tmp/dependency-warmup /root/.m2/repository/com/kohlschutter/junixsocket

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
