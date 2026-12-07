FROM public.ecr.aws/docker/library/python:3.8.20-bullseye@sha256:11da1db2f485e2560be9817f92932a29f68fefc332b0167e8c51ae308ee23337

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN sed -i '/bullseye-security/d; s|http://deb.debian.org|https://deb.debian.org|g' /etc/apt/sources.list && \
    printf '%s\n' 'Acquire::Retries "5";' 'APT::Update::Error-Mode "any";' > /etc/apt/apt.conf.d/80retries

RUN apt update && apt install -y --no-install-recommends \
    wget \
    git \
    ca-certificates \
    build-essential \
    libjpeg62-turbo-dev \
    zlib1g-dev \
    libfreetype6-dev \
    libopenjp2-7-dev \
    libtiff-dev \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 LC_ALL=C.UTF-8 PYTHONPATH=/testbed:/testbed/Tests MAX_CONCURRENCY=4

RUN python -m pip install --no-cache-dir pip==24.3.1 setuptools==68.2.2 wheel==0.42.0

RUN <<'EOF_NATIVE_TESTER'
mkdir -p /opt
cat > /opt/pillow-native-tester.patch <<'PATCH_NATIVE_TESTER'
--- a/Tests/tester.py
+++ b/Tests/tester.py
@@ -3,6 +3,7 @@
 # require that deprecation warnings are triggered
 import warnings
 warnings.simplefilter('default')
+warnings.filterwarnings('ignore', category=DeprecationWarning)
 # temporarily turn off resource warnings that warn about unclosed
 # files in the test scripts.
 try:
@@ -234,7 +235,14 @@
         if name[:5] == "test_" and type(value) is type(success):
             tests.append((value.__code__.co_firstlineno, name, value))
     tests.sort() # sort by line
+    import os
+    selected = os.environ.get('PILLOW_TEST_NODES', '').split(',')
+    module_path = 'Tests/' + os.path.basename(sys.argv[0])
+    if selected != ['']:
+        tests = [item for item in tests if module_path + '::' + item[1] in selected]
     for lineno, name, func in tests:
+        previous_failures = failure.count
+        previous_successes = success.count
         try:
             _tests = []
             func()
@@ -250,6 +258,11 @@
                 print("%s:%d: cannot call test function: %s" % (
                     sys.argv[0], lineno, v))
                 failure.count += 1
+        status = 'FAILED' if failure.count > previous_failures else 'PASSED'
+        if success.count == previous_successes and failure.count == previous_failures:
+            failure('Selected test executed no tester assertions')
+            status = 'FAILED'
+        print(status, module_path + '::' + name)
 
 def yield_test(function, *args):
     # collect delayed/generated tests
--- a/Tests/run.py
+++ b/Tests/run.py
@@ -34,6 +34,11 @@
 success = failure = 0
 include = [x for x in sys.argv[1:] if x[:2] != "--"]
 skipped = []
+selected_nodes = [arg for arg in include if '::' in arg]
+if selected_nodes:
+    os.environ['PILLOW_TEST_NODES'] = ','.join(selected_nodes)
+    include = [os.path.splitext(os.path.basename(node.split('::')[0]))[0]
+               for node in selected_nodes]
 
 python_options = " ".join(python_options)
 tester_options = " ".join(tester_options)
@@ -51,6 +56,12 @@
             sys.executable, python_options, file, tester_options
             ))
     result = out.read()
+    lines = result.splitlines()
+    for line in lines:
+        if line.startswith(('PASSED Tests/', 'FAILED Tests/')):
+            print(line)
+    result = '\n'.join(line for line in lines
+                        if not line.startswith(('PASSED Tests/', 'FAILED Tests/')))
 
     # Extract any ignore patterns
     ignore_pats = ignore_re.findall(result)
PATCH_NATIVE_TESTER
EOF_NATIVE_TESTER

ARG REPO_URL=https://github.com/python-pillow/Pillow.git
ARG BASE_COMMIT=dc1664500be0135d83182d480af341d39b5c78d7
ARG INSTANCE_ID=python-pillow__pillow-574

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
python setup.py build_ext --inplace --force
python -c 'import PIL; from PIL import Image; print(PIL.PILLOW_VERSION, Image.core.__file__); assert Image.core.PILLOW_VERSION == PIL.PILLOW_VERSION; assert Image.core.__file__.startswith("/testbed/PIL/")'
git checkout HEAD -- .
printf '%s\n' '/build/' '**/__pycache__/' '*.pyc' '*.so' '/Pillow.egg-info/' >> .git/info/exclude

test "$(git rev-parse HEAD)" = "$BASE_COMMIT"
git diff --exit-code "$BASE_COMMIT" --
worktree_status=$(git status --porcelain)
test -z "$worktree_status"
EOF_b1406053c7c0

WORKDIR /testbed
CMD ["/bin/bash"]
