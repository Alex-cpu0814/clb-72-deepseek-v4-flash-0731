FROM mirror.gcr.io/library/ubuntu:22.04@sha256:5ec03bb3441e8b0bf3b4f9cd4629a1ae763010dc3035bb8da3ae6cf026486401

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN printf '%s\n' \
    'Acquire::Retries "5";' \
    'APT::Install-Recommends "false";' \
    > /etc/apt/apt.conf.d/99-clb-downloads \
    && apt-get update -o APT::Update::Error-Mode=any \
    && apt-get install -y ca-certificates \
    && sed -i 's|http://|https://|g' /etc/apt/sources.list

RUN apt update && for attempt in 1 2 3 4; do \
    apt install -y \
    wget \
    git \
    ca-certificates \
    ant \
    curl \
    gcc \
    g++ \
    libclang-14-dev \
    libffi-dev \
    libx11-dev \
    make \
    openjdk-11-jdk-headless \
    unzip \
    xmlstarlet && break; \
    test "$attempt" -lt 4 || exit 1; \
    done \
    && rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64 LANG=C.UTF-8 LC_ALL=C.UTF-8

ARG REPO_URL=https://github.com/LWJGL/lwjgl3.git
ARG BASE_COMMIT=2c8811383487cd827f375abdc534a5d40a174edc
ARG INSTANCE_ID=lwjgl__lwjgl3-496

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
# Versions and checksums match the dependencies used for this Base revision.
while read -r checksum name artifact; do
    curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 \
        -o "bin/libs/java/${name}" "https://repo.maven.apache.org/maven2/${artifact}"
    printf '%s  %s\n' "$checksum" "bin/libs/java/${name}" | sha256sum -c -
done <<'MAVEN_ARTIFACTS'
766ad2a0783f2687962c8ad74ceecc38a28b9f72a2d085ee438b7813e928d0c7 jsr305.jar com/google/code/findbugs/jsr305/3.0.2/jsr305-3.0.2.jar
e0de160b129b2414087e01fe845609cd55caec6820cfd4d0c90fabcc7bdb8c1e jcommander.jar com/beust/jcommander/1.72/jcommander-1.72.jar
7266b68b9668ea0c4e86e384fd72ccaa29a20a2538b20c586fd3902f008b114e testng.jar org/testng/testng/6.14.3/testng-6.14.3.jar
324005d2d924de9003c75627eea2123cc5a1e6905e01510cc5948b0978bf4709 joml.jar org/joml/joml/1.9.16/joml-1.9.16.jar
79aecd73ffb5d95d88b1ac36b505fa30ae3e83788e936838e2be9a51074fd2dd jmh-core.jar org/openjdk/jmh/jmh-core/1.21/jmh-core-1.21.jar
c5636ecbc617732f5acf41f94521cf6ae4f5bc6ad3512e82416fbbaabe805fe5 jmh-generator-annprocess.jar org/openjdk/jmh/jmh-generator-annprocess/1.21/jmh-generator-annprocess-1.21.jar
df26cc58f235f477db07f753ba5a3ab243ebe5789d9f89ecf68dd62ea9a66c28 jopt-simple.jar net/sf/jopt-simple/jopt-simple/5.0.4/jopt-simple-5.0.4.jar
1e56d7b058d28b65abd256b8458e3885b674c1d588fa43cd7d1cbb9c7ef2b308 commons-math3.jar org/apache/commons/commons-math3/3.6.1/commons-math3-3.6.1.jar
MAVEN_ARTIFACTS

curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 -o /tmp/kotlin-compiler.zip \
    https://github.com/JetBrains/kotlin/releases/download/v1.3.50/kotlin-compiler-1.3.50.zip
echo '69424091a6b7f52d93eed8bba2ace921b02b113dbb71388d704f8180a6bdc6ec  /tmp/kotlin-compiler.zip' | sha256sum -c -
unzip -q /tmp/kotlin-compiler.zip -d bin/libs
rm /tmp/kotlin-compiler.zip
test "$(cat bin/libs/kotlinc/build.txt)" = "1.3.50-release-112"
chmod +x bin/libs/kotlinc/bin/*

# This third-party static library is required by the stock native build.
git init /opt/dyncall
git -C /opt/dyncall fetch --depth=1 --no-tags https://github.com/LWJGL-CI/dyncall.git 42de4c57115e34e8734c5b0c0e2cbe03244ab7b6
git -C /opt/dyncall checkout --detach FETCH_HEAD
test "$(git -C /opt/dyncall rev-parse HEAD)" = "42de4c57115e34e8734c5b0c0e2cbe03244ab7b6"
# The pinned mirror uses CRLF in its configure and make files.
find /opt/dyncall -path /opt/dyncall/.git -prune -o -type f \
    \( -name '*.sh' -o -name '*.in' -o -name '*.mk' -o -name 'configure' -o -name 'Makefile*' \) \
    -exec sed -i 's/\r$//' {} +
(
    cd /opt/dyncall
    ./configure
    make -j2
)
mkdir -p bin/libs/native/linux/x64/org/lwjgl
cp /opt/dyncall/{dyncall/libdyncall_s.a,dyncallback/libdyncallback_s.a,dynload/libdynload_s.a} \
    bin/libs/native/linux/x64/org/lwjgl/
cp /usr/lib/x86_64-linux-gnu/libffi_pic.a bin/libs/native/linux/x64/org/lwjgl/libffi.a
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
<suite name="LWJGL LLVM evaluation">
    <test name="Clang CXString and native regressions">
        <classes>
            <class name="org.lwjgl.system.MemoryUtilTest">
                <methods>
                    <include name="testUTF8" />
                </methods>
            </class>
            <class name="org.lwjgl.system.dyncall.DynCallTest">
                <methods>
                    <include name="testDynCall" />
                </methods>
            </class>
            <class name="org.lwjgl.llvm.CXStringTest">
                <methods>
                    <include name="testGetCString" />
                </methods>
            </class>
        </classes>
    </test>
</suite>
TESTNG_SUITE

RUN <<'ANT_SETTINGS'
#!/bin/bash
set -euo pipefail
# compile-tests includes JMH benchmarks and demos with these binding dependencies.
{
    printf '%s\n' 'build.type=release/3.2.2' 'build.offline=true'
    xmlstarlet sel -t -m '//*[starts-with(@name, "binding.")]/@name | //*[starts-with(@property, "binding.")]/@property' \
        -v . -n /testbed/config/build-bindings.xml |
        sort -u |
        awk '/^binding\.(egl|glfw|jemalloc|libdivide|llvm|openal|opencl|opengl|rpmalloc|stb|vulkan)$/ { print $0 "=true"; next }
            $0 != "binding.DISABLE_CHECKS" { print $0 "=false" }'
} > /opt/clb/lwjgl-llvm.properties
ln -s /testbed/config/build-assets.xml /testbed/config/build-bindings.xml \
    /testbed/config/build-definitions.xml /testbed/config/linux /opt/clb/lwjgl-config/ \
    && printf '%s\n' \
        'config=/opt/clb/lwjgl-config' \
        'gcc.version=11' \
        'jvmargs=-Dorg.lwjgl.librarypath=/testbed/bin/libs/native -Dorg.lwjgl.llvm.clang.libname=/usr/lib/llvm-14/lib/libclang.so' \
        >> /opt/clb/lwjgl-llvm.properties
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
