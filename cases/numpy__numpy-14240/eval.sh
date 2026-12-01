#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 965ea2ff417bcb285beca5c36cd02a8790a3d8f6
git checkout 965ea2ff417bcb285beca5c36cd02a8790a3d8f6 -- numpy/core/tests/test_regression.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/numpy/core/tests/test_regression.py b/numpy/core/tests/test_regression.py
index 944d053..c5289f6 100644
--- a/numpy/core/tests/test_regression.py
+++ b/numpy/core/tests/test_regression.py
@@ -436,6 +436,32 @@ class TestRegression(object):
 
         assert_raises(KeyError, np.lexsort, BuggySequence())
 
+    def test_lexsort_zerolen_custom_strides(self):
+        # Ticket #14228
+        xs = np.array([], dtype='i8')
+        assert xs.strides == (8,)
+        assert np.lexsort((xs,)).shape[0] == 0 # Works
+
+        xs.strides = (16,)
+        assert np.lexsort((xs,)).shape[0] == 0 # Was: MemoryError
+
+    def test_lexsort_zerolen_custom_strides_2d(self):
+        xs = np.array([], dtype='i8')
+
+        xs.shape = (0, 2)
+        xs.strides = (16, 16)
+        assert np.lexsort((xs,), axis=0).shape[0] == 0
+
+        xs.shape = (2, 0)
+        xs.strides = (16, 16)
+        assert np.lexsort((xs,), axis=0).shape[0] == 2
+
+    def test_lexsort_zerolen_element(self):
+        dt = np.dtype([])  # a void dtype with no fields
+        xs = np.empty(4, dt)
+
+        assert np.lexsort((xs,)).shape[0] == xs.shape[0]
+
     def test_pickle_py2_bytes_encoding(self):
         # Check that arrays and scalars pickled on Py2 are
         # unpickleable on Py3 using encoding='bytes'
EOF_114329324912
: '>>>>> Start Test Output'
(python3.8-dbg runtests.py -j 4 \
    -t numpy/core/tests/test_regression.py::TestRegression::test_lexsort \
    -t numpy/core/tests/test_regression.py::TestRegression::test_lexsort_invalid_sequence \
    -t numpy/core/tests/test_regression.py::TestRegression::test_lexsort_zerolen_custom_strides \
    -t numpy/core/tests/test_regression.py::TestRegression::test_lexsort_zerolen_custom_strides_2d \
    -- -vv --color=no -o console_output_style=classic 2>&1) | cat
: '>>>>> End Test Output'
git checkout 965ea2ff417bcb285beca5c36cd02a8790a3d8f6 -- numpy/core/tests/test_regression.py
