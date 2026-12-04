#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff b780969870a9dd8b42b88c8317679e125b5e2aae
git checkout b780969870a9dd8b42b88c8317679e125b5e2aae -- tests/test_device.py tests/test_surface.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/tests/test_surface.py b/tests/test_surface.py
index 7f69f96..1d222b7 100644
--- a/tests/test_surface.py
+++ b/tests/test_surface.py
@@ -242,6 +242,15 @@ def test_script_surface():
     assert b"paint" in f.getvalue()
 
 
+def test_script_device_device_ref():
+    f = io.BytesIO()
+    dev = cairo.ScriptDevice(f)
+    surface = cairo.ScriptSurface(dev, cairo.Content.COLOR_ALPHA, 42, 10)
+    del dev
+    for i in range(10):
+        surface.get_device()
+
+
 def test_script_surface_create_for_target():
     # paint the script proxy
     f = io.BytesIO()
EOF_114329324912
python setup.py build_ext --inplace --force || exit 2
: '>>>>> Start Test Output'
(python -m pytest --forked -vv --color=no \
    tests/test_device.py::test_get_device \
    tests/test_surface.py::test_script_surface \
    tests/test_surface.py::test_script_surface_create_for_target \
    tests/test_surface.py::test_script_device_device_ref) | cat
: '>>>>> End Test Output'
git checkout b780969870a9dd8b42b88c8317679e125b5e2aae -- tests/test_device.py tests/test_surface.py
