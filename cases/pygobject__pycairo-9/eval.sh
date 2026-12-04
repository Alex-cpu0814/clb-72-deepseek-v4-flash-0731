#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff eeea4de31f9c8f4496f5695ee0258040b401f0b4
git checkout eeea4de31f9c8f4496f5695ee0258040b401f0b4 -- tests/test_api.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/tests/test_api.py b/tests/test_api.py
index 20bb058..bc9ca03 100644
--- a/tests/test_api.py
+++ b/tests/test_api.py
@@ -61,6 +61,16 @@ def test_matrix():
     m.scale(1.5, 2.5)
     m.translate(10, 20)
 
+    with pytest.raises(TypeError):
+        m * 42
+
+    with pytest.raises(TypeError):
+        m + 42
+
+    assert m != 42
+    assert m == m
+    assert m != cairo.Matrix()
+
 
 def test_path():
     # AttributeError: 'module' object has no attribute 'Path'
EOF_114329324912
python setup.py build_ext --inplace --force || exit 2
: '>>>>> Start Test Output'
(python -m pytest --forked -vv --color=no \
    tests/test_api.py::test_context \
    tests/test_api.py::test_error \
    tests/test_api.py::test_pattern \
    tests/test_api.py::test_matrix) | cat
: '>>>>> End Test Output'
git checkout eeea4de31f9c8f4496f5695ee0258040b401f0b4 -- tests/test_api.py
