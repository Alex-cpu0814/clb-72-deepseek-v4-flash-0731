#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff fc2518ba6b11fc52b0ff477b9e83576be90562d8
git checkout fc2518ba6b11fc52b0ff477b9e83576be90562d8 -- numpy/core/tests/test_multiarray.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/numpy/core/tests/test_multiarray.py b/numpy/core/tests/test_multiarray.py
index 2edcc68..86a8cff 100644
--- a/numpy/core/tests/test_multiarray.py
+++ b/numpy/core/tests/test_multiarray.py
@@ -845,6 +845,13 @@ class TestCreation:
         assert_raises(ValueError, np.zeros, shape, dtype=np.int8)
         assert_raises(ValueError, np.ones, shape, dtype=np.int8)
 
+    @pytest.mark.skipif(np.dtype(np.intp).itemsize != 8,
+                        reason="malloc may not fail on 32 bit systems")
+    def test_malloc_fails(self):
+        # This test is guaranteed to fail due to a too large allocation
+        with assert_raises(np.core._exceptions._ArrayMemoryError):
+            np.empty(np.iinfo(np.intp).max, dtype=np.uint8)
+
     def test_zeros(self):
         types = np.typecodes['AllInteger'] + np.typecodes['AllFloat']
         for dt in types:
EOF_114329324912
: '>>>>> Start Test Output'
(python3.8-dbg runtests.py -j 4 -t numpy/core/tests/test_multiarray.py::TestCreation::test_zeros -- -vv --color=no -o console_output_style=classic 2>&1 && python3.8-dbg runtests.py -j 4 -t numpy/core/tests/test_multiarray.py::TestCreation::test_malloc_fails -- -vv --color=no -o console_output_style=classic -R 3:3 2>&1 | awk '$2 == "LEAKED" { print "FAILED " $1; leaked = 1; next } { print } END { exit leaked }') | cat
: '>>>>> End Test Output'
git checkout fc2518ba6b11fc52b0ff477b9e83576be90562d8 -- numpy/core/tests/test_multiarray.py
