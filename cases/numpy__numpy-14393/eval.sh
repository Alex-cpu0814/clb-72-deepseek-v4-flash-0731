#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 495d352bf325f44d78001f059d625123e49f027e
git checkout 495d352bf325f44d78001f059d625123e49f027e -- numpy/core/tests/test_dtype.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/numpy/core/tests/test_dtype.py b/numpy/core/tests/test_dtype.py
index f60eab6..f5ca775 100644
--- a/numpy/core/tests/test_dtype.py
+++ b/numpy/core/tests/test_dtype.py
@@ -419,6 +419,31 @@ class TestRecord(object):
         assert_raises(ValueError, np.dtype,
                 {'formats': ['i4', 'i4'], 'f0': ('i4', 0), 'f1':('i4', 4)})
 
+    def test_fieldless_views(self):
+        a = np.zeros(2, dtype={'names':[], 'formats':[], 'offsets':[], 
+                               'itemsize':8})
+        assert_raises(ValueError, a.view, np.dtype([]))
+
+        d = np.dtype((np.dtype([]), 10))
+        assert_equal(d.shape, (10,))
+        assert_equal(d.itemsize, 0)
+        assert_equal(d.base, np.dtype([]))
+
+        arr = np.fromiter((() for i in range(10)), [])
+        assert_equal(arr.dtype, np.dtype([]))
+        assert_raises(ValueError, np.frombuffer, b'', dtype=[])
+        assert_equal(np.frombuffer(b'', dtype=[], count=2),
+                     np.empty(2, dtype=[]))
+
+        assert_raises(ValueError, np.dtype, ([], 'f8'))
+        assert_raises(ValueError, np.zeros(1, dtype='i4').view, [])
+
+        assert_equal(np.zeros(2, dtype=[]) == np.zeros(2, dtype=[]),
+                     np.ones(2, dtype=bool))
+
+        assert_equal(np.zeros((1, 2), dtype=[]) == a,
+                     np.ones((1, 2), dtype=bool))
+
 
 class TestSubarray(object):
     def test_single_subarray(self):
EOF_114329324912
: '>>>>> Start Test Output'
(python3.8-dbg runtests.py -j 4 \
    -t numpy/core/tests/test_dtype.py::TestRecord::test_partial_dict \
    -t numpy/core/tests/test_dtype.py::TestSubarray::test_single_subarray \
    -t numpy/core/tests/test_dtype.py::TestRecord::test_fieldless_views \
    -- -vv --color=no -o console_output_style=classic 2>&1) | cat
: '>>>>> End Test Output'
git checkout 495d352bf325f44d78001f059d625123e49f027e -- numpy/core/tests/test_dtype.py
