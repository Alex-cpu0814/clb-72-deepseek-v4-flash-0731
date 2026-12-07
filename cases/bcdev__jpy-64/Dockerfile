FROM public.ecr.aws/docker/library/python:3.8.20-bullseye@sha256:11da1db2f485e2560be9817f92932a29f68fefc332b0167e8c51ae308ee23337

ENV TZ=Etc/UTC

COPY --from=docker.io/library/eclipse-temurin:8-jdk-jammy@sha256:d57e5d0e3e5dd4cabb74feccfdb36249a58c76a3354a33ee8737813df93b7e0d /opt/java/openjdk /opt/java/openjdk
ENV PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 LANG=C.UTF-8 JAVA_HOME=/opt/java/openjdk PYTHONPATH=/testbed:/testbed/src/main/python PYTHONDONTWRITEBYTECODE=1

ADD --checksum=sha256:7a9cdf674fc1703d6382f5f330b3d110ea1b512b51f1652846d9e4e8a588d766 https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/3.9.9/apache-maven-3.9.9-bin.tar.gz /tmp/apache-maven.tar.gz
RUN tar -xzf /tmp/apache-maven.tar.gz -C /opt && mv /opt/apache-maven-3.9.9 /opt/maven && rm /tmp/apache-maven.tar.gz
ENV MAVEN_HOME=/opt/maven PATH=/opt/java/openjdk/bin:/opt/maven/bin:${PATH}

ARG REPO_URL=https://github.com/bcdev/jpy.git
ARG BASE_COMMIT=f7ed3ffcb94991dc7e6fcee40d19c5247f07f642
ARG INSTANCE_ID=bcdev__jpy-64

RUN <<'EOF_b1406053c7c0'
#!/bin/bash
set -euo pipefail
git --version
git clone -o origin --single-branch "$REPO_URL" /testbed
cd /testbed
git reset --hard "$BASE_COMMIT"
# Git 2.17.1 can fail during gc if origin/HEAD is left dangling.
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
python3 setup.py clean build_ext --inplace --force
python3 -c 'import os, jpy, jpyutil; print(jpy.__file__); assert os.path.abspath(jpy.__file__).startswith("/testbed/"); jpyutil.init_jvm(); assert jpy.has_jvm()'
printf '%s\n' '/build/' '/target/' '/*.so' '/src/main/python/*.so' >> .git/info/exclude
# Warm Maven dependencies with retries so eval.sh can compile offline.
mvn -B clean test-compile || mvn -B clean test-compile || mvn -B clean test-compile || mvn -B clean test-compile || mvn -B clean test-compile
mvn -o -B clean test-compile

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
COPY run_unittest.py /opt/clb/run_unittest.py
