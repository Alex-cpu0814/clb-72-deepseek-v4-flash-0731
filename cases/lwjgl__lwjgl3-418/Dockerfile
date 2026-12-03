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
    g++ \
    libx11-dev \
    make \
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
ARG BASE_COMMIT=2c007161cff7ba12023ae48dd28a7856c0c6da3d
ARG INSTANCE_ID=lwjgl__lwjgl3-418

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
mkdir -p bin/libs/java /opt/clb
# The dependency versions are declared by this Base's update-dependencies.xml.
while read -r checksum name artifact; do
    curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 \
        -o "bin/libs/java/${name}" "https://repo.maven.apache.org/maven2/${artifact}"
    printf '%s  %s\n' "$checksum" "bin/libs/java/${name}" | sha256sum -c -
done <<'MAVEN_ARTIFACTS'
766ad2a0783f2687962c8ad74ceecc38a28b9f72a2d085ee438b7813e928d0c7 jsr305.jar com/google/code/findbugs/jsr305/3.0.2/jsr305-3.0.2.jar
e0de160b129b2414087e01fe845609cd55caec6820cfd4d0c90fabcc7bdb8c1e jcommander.jar com/beust/jcommander/1.72/jcommander-1.72.jar
0d462f670c3a5ccd471991b120043f84a1943394df291dec9564cdc29cabe384 testng.jar org/testng/testng/6.13.1/testng-6.13.1.jar
29966f32b42c44601dba04602bab30d1f341bf7b79d6c07b8287ebd0db63cfac joml.jar org/joml/joml/1.9.9/joml-1.9.9.jar
MAVEN_ARTIFACTS

curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 -o /tmp/kotlin-compiler.zip \
    https://github.com/JetBrains/kotlin/releases/download/v1.2.71/kotlin-compiler-1.2.71.zip
echo 'e48292fdfed42f44230bc01f92ffd17002101d8c5aeedfa3dba3cb29c5b6ea7b  /tmp/kotlin-compiler.zip' | sha256sum -c -
unzip -q /tmp/kotlin-compiler.zip -d bin/libs
rm /tmp/kotlin-compiler.zip
test "$(cat bin/libs/kotlinc/build.txt)" = "1.2.71-release-64"
chmod +x bin/libs/kotlinc/bin/*

# Prepare third-party static archives for the project's native build.
git init /opt/dyncall
git -C /opt/dyncall fetch --depth=1 --no-tags https://github.com/LWJGL-CI/dyncall.git 42de4c57115e34e8734c5b0c0e2cbe03244ab7b6
git -C /opt/dyncall checkout --detach FETCH_HEAD
test "$(git -C /opt/dyncall rev-parse HEAD)" = "42de4c57115e34e8734c5b0c0e2cbe03244ab7b6"
find /opt/dyncall -path /opt/dyncall/.git -prune -o -type f \
    \( -name '*.sh' -o -name '*.in' -o -name '*.mk' -o -name 'configure' -o -name 'Makefile*' \) \
    -exec sed -i 's/\r$//' {} +
(
    cd /opt/dyncall
    ./configure
    make -j2
)
mkdir -p bin/libs/linux/x64
cp /opt/dyncall/{dyncall/libdyncall_s.a,dyncallback/libdyncallback_s.a,dynload/libdynload_s.a} \
    bin/libs/linux/x64/
rm -rf /opt/dyncall

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
COPY <<'TESTNG_SUITE' /opt/clb/lwjgl-config/tests.xml
<!DOCTYPE suite SYSTEM "http://testng.org/testng-1.0.dtd">
<suite name="LWJGL OpenVR evaluation">
    <test name="Nullable game poses and native regressions">
        <classes>
            <class name="org.lwjgl.system.MemoryUtilTest">
                <methods>
                    <include name="testAddress" />
                </methods>
            </class>
            <class name="org.lwjgl.system.dyncall.DynCallTest">
                <methods>
                    <include name="testDynCall" />
                </methods>
            </class>
            <class name="org.lwjgl.openvr.VRCompositorTest">
                <methods>
                    <include name="testWaitGetPosesWithoutGamePoseArray" />
                </methods>
            </class>
        </classes>
    </test>
</suite>
TESTNG_SUITE

# The Base normalizes some relative include paths against the project root.
ENV CPATH=/testbed/modules/lwjgl/core/src/main/c/dyncall:/testbed/modules/lwjgl/opengles/src/main/c:/testbed/modules/lwjgl/par/src/main/c:/testbed/modules/lwjgl/rpmalloc/src/main/c:/testbed/modules/lwjgl/sse/src/main/c:/testbed/modules/lwjgl/yoga/src/main/c

RUN <<'ANT_SETTINGS'
#!/bin/bash
set -euo pipefail
# The Base's forEachBinding compiles every module with tests, even for false flags.
# EGL/GLES supplies the OpenCL interoperability templates those tests depend on.
{
    printf '%s\n' 'build.type=release/3.2.0' 'build.offline=true'
    xmlstarlet sel -t -m '//*[starts-with(@name, "binding.")]/@name | //*[starts-with(@property, "binding.")]/@property' \
        -v . -n /testbed/config/build-bindings.xml |
        sort -u |
        awk '/^binding\.(egl|opencl|opengles|openvr|par|rpmalloc|sse|yoga)$/ { print $0 "=true"; next }
            $0 != "binding.DISABLE_CHECKS" { print $0 "=false" }'
} > /opt/clb/lwjgl-openvr.properties
ln -s /testbed/config/build-assets.xml /testbed/config/build-bindings.xml \
    /testbed/config/build-definitions.xml /testbed/config/linux /opt/clb/lwjgl-config/
printf '%s\n' \
    'config=/opt/clb/lwjgl-config' \
    'gcc.version=11' \
    'jvmargs=-Dorg.lwjgl.librarypath=/testbed/bin/libs' \
    >> /opt/clb/lwjgl-openvr.properties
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
