FROM mirror.gcr.io/library/eclipse-temurin:8-jdk-jammy@sha256:d57e5d0e3e5dd4cabb74feccfdb36249a58c76a3354a33ee8737813df93b7e0d

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN printf '%s\n' \
    'Acquire::Retries "5";' \
    'Acquire::Languages "none";' \
    'APT::Install-Recommends "false";' \
    > /etc/apt/apt.conf.d/99-clb-downloads \
    && printf '%s\n' \
        'deb https://mirrors.aliyun.com/ubuntu/ jammy main universe' \
        'deb https://mirrors.aliyun.com/ubuntu/ jammy-updates main universe' \
        'deb https://mirrors.aliyun.com/ubuntu/ jammy-security main universe' \
        > /etc/apt/sources.list

RUN apt update && for attempt in 1 2 3 4; do \
    apt install -y \
    wget \
    git \
    ca-certificates \
    curl \
    gcc \
    libc6-dev \
    libffi-dev \
    libx11-dev \
    unzip \
    xmlstarlet && break; \
    test "$attempt" -lt 4 || exit 1; \
    done \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 \
    https://archive.apache.org/dist/ant/binaries/apache-ant-1.10.12-bin.tar.gz \
    -o /tmp/ant.tar.gz \
    && echo '4b3b557279bae4fb80210a5679180fdae3498b44cfd13368e3386e2a21dd853b  /tmp/ant.tar.gz' | sha256sum -c - \
    && tar -xzf /tmp/ant.tar.gz -C /opt \
    && rm -rf /tmp/ant.tar.gz /opt/apache-ant-1.10.12/manual
ENV ANT_HOME=/opt/apache-ant-1.10.12 JAVA_HOME=/opt/java/openjdk LANG=C.UTF-8 LC_ALL=C.UTF-8
ENV PATH="${ANT_HOME}/bin:${JAVA_HOME}/bin:${PATH}"

ARG REPO_URL=https://github.com/LWJGL/lwjgl3.git
ARG BASE_COMMIT=1fa5a394949cad836a104d8e5093f734d26ff8e1
ARG INSTANCE_ID=lwjgl__lwjgl3-115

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
mkdir -p libs/linux/x64 /opt/clb
# Versions from this Base's update-dependencies.xml.
while read -r checksum name artifact; do
    curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 \
        -o "libs/${name}" "https://repo.maven.apache.org/maven2/${artifact}"
    printf '%s  %s\n' "$checksum" "libs/${name}" | sha256sum -c -
done <<'MAVEN_ARTIFACTS'
a7313fcfde070930e40ec79edf3c5948cf34e4f0d25cb3a09f9963d8bdd84113 jcommander.jar com/beust/jcommander/1.48/jcommander-1.48.jar
0811dcf08fe329ef5d4d37d51a6a00032697e7f54ba84c6687bbf7cd39d29fec testng.jar org/testng/testng/6.8.21/testng-6.8.21.jar
MAVEN_ARTIFACTS

# Same compiler build as Base, from JetBrains' official release archive.
curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 \
    https://github.com/JetBrains/kotlin/releases/download/build-1.0.0-beta-1103/kotlin-compiler-1.0.0-beta-1103.zip \
    -o /tmp/kotlin-compiler.zip
echo '7636819143d5c7332f5fa5c29c1b7701c861ae6541e02a1ccae10af6ac90c980  /tmp/kotlin-compiler.zip' | sha256sum -c -
unzip -q /tmp/kotlin-compiler.zip -d libs
rm /tmp/kotlin-compiler.zip
test "$(cat libs/kotlinc/build.txt)" = "1.0.0-beta-1103"
chmod +x libs/kotlinc/bin/*
touch libs/touch.txt

# Third-party archive only; Ant compiles LWJGL Java/JNI code during evaluation.
cp /usr/lib/x86_64-linux-gnu/libffi.a libs/linux/x64/

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
COPY <<'TESTNG_SUITE' /opt/clb/lwjgl-config/tests.xml
<!DOCTYPE suite SYSTEM "http://testng.org/testng-1.0.dtd">
<suite name="LWJGL Pointer initialization evaluation">
    <test name="Initialization regression and existing core tests">
        <classes>
            <class name="org.lwjgl.system.MemoryUtilTest">
                <methods>
                    <include name="testAddress" />
                </methods>
            </class>
            <class name="org.lwjgl.system.APIBufferTest">
                <methods>
                    <include name="testAlignment" />
                </methods>
            </class>
            <class name="org.lwjgl.system.PointerInitializationTest">
                <methods>
                    <include name="testPointerInitializationBeforeMemoryUtil" />
                </methods>
            </class>
        </classes>
    </test>
</suite>
TESTNG_SUITE

ENV CPATH=/testbed/modules/core/src/main/include/system:/testbed/modules/core/src/main/include/system/linux:/testbed/modules/core/src/main/include/system/libffi:/testbed/modules/core/src/main/include/system/jemalloc:/testbed/modules/core/src/main/include/system/xxhash:/testbed/modules/core/src/main/c/system/xxhash

RUN <<'ANT_SETTINGS'
#!/bin/bash
set -euo pipefail
ln -s /testbed/config/build-assets.xml /testbed/config/build-bindings.xml \
    /testbed/config/build-definitions.xml /testbed/config/linux /opt/clb/lwjgl-config/
cat > /opt/clb/lwjgl-pointer.properties <<'PROPERTIES'
build.offline=true
binding.stb=false
binding.glfw=false
binding.openal=false
binding.opencl=false
binding.opengl=false
binding.opengles=false
binding.egl=false
binding.ovr=false
binding.macosx.objc=false
config=/opt/clb/lwjgl-config
jvmargs=-Dorg.lwjgl.librarypath=/testbed/libs -Dorg.lwjgl.system.allocator=system
PROPERTIES
ANT_SETTINGS

COPY <<'TESTNG_FORMATTER' /opt/clb/format-testng-results.sh
#!/bin/bash
set -euo pipefail
trap 'printf "%s\n" ">>>>> Tests Errored" "Invalid or missing TestNG XML report" >&2' ERR

report=$1
suite=$2
test -s "$report"

# Only TestNG needs the suite's external DTD.
expected=$(sed '1{/^<!DOCTYPE /d;}' "$suite" |
    xmlstarlet sel -t -m '/suite/test/classes/class/methods/include' \
        -v '../../@name' -o '::' -v '@name' -n)
results=$(xmlstarlet sel -t -m '/testng-results//class/test-method[not(@is-config="true")]' \
    -v '@status' -o ' ' -v '../@name' -o '::' -v '@name' -n "$report" |
    awk -v expected="$expected" '
        BEGIN {
            count = split(expected, ids, "\n")
            for (i = 1; i <= count; i++) remaining[ids[i]] = 1
            status["PASS"] = "PASSED"
            status["FAIL"] = "FAILED"
            status["SKIP"] = "SKIPPED"
        }
        NF != 2 || !($1 in status) || !($2 in remaining) { exit 2 }
        { delete remaining[$2]; print status[$1], $2 }
        END { if (NR != count) exit 2 }
    ')
printf '%s\n' "$results"
if grep -Eq "^(FAILED|SKIPPED) " <<< "$results"; then exit 1; fi
TESTNG_FORMATTER
