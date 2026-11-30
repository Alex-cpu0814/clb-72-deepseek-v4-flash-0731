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
    libffi-dev=3.4.2-4 \
    libx11-dev \
    make \
    openjdk-17-jdk-headless \
    unzip \
    xmlstarlet && break; \
    test "$attempt" -lt 4 || exit 1; \
    done \
    && rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64 LANG=C.UTF-8 LC_ALL=C.UTF-8

ARG REPO_URL=https://github.com/LWJGL/lwjgl3.git
ARG BASE_COMMIT=307ebed6ef6ba420b2165ddb2ec21dd9a37479df
ARG INSTANCE_ID=lwjgl__lwjgl3-673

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
# The Ant build expects these Base-declared dependencies in bin/libs.
while read -r checksum name artifact; do
    curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 \
        -o "bin/libs/java/${name}" "https://repo.maven.apache.org/maven2/${artifact}"
    printf '%s  %s\n' "$checksum" "bin/libs/java/${name}" | sha256sum -c -
done <<'MAVEN_ARTIFACTS'
766ad2a0783f2687962c8ad74ceecc38a28b9f72a2d085ee438b7813e928d0c7 jsr305.jar com/google/code/findbugs/jsr305/3.0.2/jsr305-3.0.2.jar
1c9e85e272d0708c6a591dc74828c71603053b48cc75ae83cce56912a2aa063b jsr305-sources.jar com/google/code/findbugs/jsr305/3.0.2/jsr305-3.0.2-sources.jar
f28e9e881f5dcf2d197c447778369e3b2dc1a09742402577e87da58df21b86c0 testng.jar org/testng/testng/7.4.0/testng-7.4.0.jar
7cbff3a284c29a6d983aa4e4336d3a33e2e97f1aad2f78b0176c10d36ef220ec testng-sources.jar org/testng/testng/7.4.0/testng-7.4.0-sources.jar
7891debb84b5f83e9bd57593ebece3399abbe0fd938cf306b3534c57913b9615 jcommander.jar com/beust/jcommander/1.78/jcommander-1.78.jar
83168112220ac912a3dba0eebae90a4da5bf1e24b1bafd401e3d4f9f598bb2cb jquery.jar org/webjars/jquery/3.5.1/jquery-3.5.1.jar
f7b444565912ed322072c87b1a81125d826f3e0b35a07160d6994955fe1d52b6 joml.jar org/joml/joml/1.10.1/joml-1.10.1.jar
fb733853b36c90b52be2d06aa14899b16095bc5268a35a5c8948791baf742a96 joml-sources.jar org/joml/joml/1.10.1/joml-1.10.1-sources.jar
b1944c6c9b476abdd5756e04cff8b576c6a11728133d2bc54738ba785d9c8743 jmh-core.jar org/openjdk/jmh/jmh-core/1.33/jmh-core-1.33.jar
fc73b0f371cf4896a0e21636a32cffeacd7e422d417e781a0c2d9f62a7275988 jmh-core-sources.jar org/openjdk/jmh/jmh-core/1.33/jmh-core-1.33-sources.jar
19948b4b281c66d9f31217d347f1a7b77b471ebcb67d2c3fc49c914de5906c16 jmh-generator-annprocess.jar org/openjdk/jmh/jmh-generator-annprocess/1.33/jmh-generator-annprocess-1.33.jar
df26cc58f235f477db07f753ba5a3ab243ebe5789d9f89ecf68dd62ea9a66c28 jopt-simple.jar net/sf/jopt-simple/jopt-simple/5.0.4/jopt-simple-5.0.4.jar
1e56d7b058d28b65abd256b8458e3885b674c1d588fa43cd7d1cbb9c7ef2b308 commons-math3.jar org/apache/commons/commons-math3/3.6.1/commons-math3-3.6.1.jar
MAVEN_ARTIFACTS

# Ant includes bin/libs/native on the TestNG classpath. Supply its default HTML reporter resource there.
unzip -q bin/libs/java/jquery.jar 'META-INF/resources/webjars/jquery/3.5.1/jquery.min.js' -d bin/libs/native

curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 -o /tmp/kotlin-compiler.zip \
    https://github.com/JetBrains/kotlin/releases/download/v1.5.21/kotlin-compiler-1.5.21.zip
echo 'f3313afdd6abf1b8c75c6292f4e41f2dbafefc8f6c72762c7ba9b3daeef5da59  /tmp/kotlin-compiler.zip' | sha256sum -c -
unzip -q /tmp/kotlin-compiler.zip -d bin/libs
rm /tmp/kotlin-compiler.zip
test "$(cat bin/libs/kotlinc/build.txt)" = "1.5.21-release-314"
chmod +x bin/libs/kotlinc/bin/*

echo 'fe417849a4af3c711b6b94f45219fbeb788896aaab478dd1806ecc23a8cfb85e  /usr/lib/x86_64-linux-gnu/libffi_pic.a' | sha256sum -c -
install -D -m 0644 /usr/lib/x86_64-linux-gnu/libffi_pic.a bin/libs/native/linux/x64/org/lwjgl/libffi.a

# The stock compile-tests target also compiles JMH benchmarks and demos that use these bindings.
{
    printf '%s\n' 'build.type=release/3.3.0' 'build.offline=true'
    xmlstarlet sel -t -m '//*[starts-with(@name, "binding.")]/@name | //*[starts-with(@property, "binding.")]/@property' \
        -v . -n config/build-bindings.xml |
        sort -u |
        awk '/^binding\.(glfw|jemalloc|libdivide|openal|opengl|rpmalloc|stb|vulkan)$/ { print $0 "=true"; next }
            $0 != "binding.DISABLE_CHECKS" { print $0 "=false" }'
} > /opt/clb/lwjgl-vulkan.properties
grep -qx 'binding.vulkan=true' /opt/clb/lwjgl-vulkan.properties

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
COPY <<'TESTNG_SUITE' /opt/clb/lwjgl-config/tests.xml
<!DOCTYPE suite SYSTEM "https://testng.org/testng-1.0.dtd">
<suite name="LWJGL Vulkan evaluation">
    <test name="Vulkan framebuffer">
        <classes>
            <class name="org.lwjgl.vulkan.VulkanTest">
                <methods>
                    <include name="testParse" />
                </methods>
            </class>
            <class name="org.lwjgl.vulkan.VkFramebufferCreateInfoTest">
                <methods>
                    <include name="testNullAttachmentsPreserveAttachmentCount" />
                    <include name="testNullAttachmentsPassGeneratedValidation" />
                </methods>
            </class>
        </classes>
    </test>
</suite>
TESTNG_SUITE

RUN ln -s /testbed/config/build-assets.xml /testbed/config/build-bindings.xml \
    /testbed/config/build-definitions.xml /testbed/config/linux /opt/clb/lwjgl-config/ \
    && printf '%s\n' \
        'config=/opt/clb/lwjgl-config' \
        'gcc.version=11' \
        'jvmargs=-Dorg.lwjgl.librarypath=/testbed/bin/libs/native/linux/x64/org/lwjgl -Dorg.lwjgl.vulkan.explicitInit=true' \
        >> /opt/clb/lwjgl-vulkan.properties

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
TESTNG_FORMATTER
