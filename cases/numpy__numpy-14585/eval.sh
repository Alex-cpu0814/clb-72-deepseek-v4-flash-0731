#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 663b161074580a340201da1765e3618c086ff8dc
git checkout 663b161074580a340201da1765e3618c086ff8dc -- numpy/lib/tests/test_index_tricks.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/numpy/lib/tests/test_index_tricks.py b/numpy/lib/tests/test_index_tricks.py
index a5cdda0..dbe445c 100644
--- a/numpy/lib/tests/test_index_tricks.py
+++ b/numpy/lib/tests/test_index_tricks.py
@@ -175,6 +175,24 @@ class TestRavelUnravelIndex(object):
         assert_raises_regex(
             ValueError, "out of bounds", np.unravel_index, [1], ())
 
+    @pytest.mark.parametrize("mode", ["clip", "wrap", "raise"])
+    def test_empty_array_ravel(self, mode):
+        res = np.ravel_multi_index(
+                    np.zeros((3, 0), dtype=np.intp), (2, 1, 0), mode=mode)
+        assert(res.shape == (0,))
+
+        with assert_raises(ValueError):
+            np.ravel_multi_index(
+                    np.zeros((3, 1), dtype=np.intp), (2, 1, 0), mode=mode)
+
+    def test_empty_array_unravel(self):
+        res = np.unravel_index(np.zeros(0, dtype=np.intp), (2, 1, 0))
+        # res is a tuple of three empty arrays
+        assert(len(res) == 3)
+        assert(all(a.shape == (0,) for a in res))
+
+        with assert_raises(ValueError):
+            np.unravel_index([1], (2, 1, 0))
 
 class TestGrid(object):
     def test_basic(self):
EOF_114329324912
: '>>>>> Start Test Output'
(ulimit -c 0 && python3.8-dbg runtests.py -j 4 \
    -t numpy/lib/tests/test_index_tricks.py::TestRavelUnravelIndex::test_big_indices \
    -t numpy/lib/tests/test_index_tricks.py::TestRavelUnravelIndex::test_dtypes \
    -t 'numpy/lib/tests/test_index_tricks.py::TestRavelUnravelIndex::test_empty_array_ravel[clip]' \
    -t 'numpy/lib/tests/test_index_tricks.py::TestRavelUnravelIndex::test_empty_array_ravel[wrap]' \
    -- --forked -vv --color=no -o console_output_style=classic 2>&1) | cat
: '>>>>> End Test Output'
git checkout 663b161074580a340201da1765e3618c086ff8dc -- numpy/lib/tests/test_index_tricks.py
