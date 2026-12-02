#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 0fd5f2506bf2f41b023392c945312e5a1a3eb819
git checkout 0fd5f2506bf2f41b023392c945312e5a1a3eb819 -- numpy/lib/tests/test_index_tricks.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/numpy/lib/tests/test_index_tricks.py b/numpy/lib/tests/test_index_tricks.py
index 3246f68..028bba3 100644
--- a/numpy/lib/tests/test_index_tricks.py
+++ b/numpy/lib/tests/test_index_tricks.py
@@ -77,6 +77,26 @@ class TestRavelUnravelIndex(object):
             [[3, 6, 6], [4, 5, 1]])
         assert_equal(np.unravel_index(1621, (6, 7, 8, 9)), [3, 1, 4, 1])
 
+    def test_empty_indices(self):
+        msg1 = 'indices must be integral: the provided empty sequence was'
+        msg2 = 'only int indices permitted'
+        assert_raises_regex(TypeError, msg1, np.unravel_index, [], (10, 3, 5))
+        assert_raises_regex(TypeError, msg1, np.unravel_index, (), (10, 3, 5))
+        assert_raises_regex(TypeError, msg2, np.unravel_index, np.array([]),
+                            (10, 3, 5))
+        assert_equal(np.unravel_index(np.array([],dtype=int), (10, 3, 5)),
+                     [[], [], []])
+        assert_raises_regex(TypeError, msg1, np.ravel_multi_index, ([], []),
+                            (10, 3))
+        assert_raises_regex(TypeError, msg1, np.ravel_multi_index, ([], ['abc']),
+                            (10, 3))
+        assert_raises_regex(TypeError, msg2, np.ravel_multi_index,
+                    (np.array([]), np.array([])), (5, 3))
+        assert_equal(np.ravel_multi_index(
+                (np.array([], dtype=int), np.array([], dtype=int)), (5, 3)), [])
+        assert_equal(np.ravel_multi_index(np.array([[], []], dtype=int),
+                     (5, 3)), [])
+
     def test_big_indices(self):
         # ravel_multi_index for big indices (issue #7546)
         if np.intp == np.int64:
EOF_114329324912
: '>>>>> Start Test Output'
(python3.8-dbg runtests.py -j 4 \
    -t numpy/lib/tests/test_index_tricks.py::TestRavelUnravelIndex::test_big_indices \
    -t numpy/lib/tests/test_index_tricks.py::TestRavelUnravelIndex::test_dtypes \
    -t numpy/lib/tests/test_index_tricks.py::TestRavelUnravelIndex::test_empty_indices \
    -- -vv -o markers=slow --color=no -o console_output_style=classic 2>&1) | cat
: '>>>>> End Test Output'
git checkout 0fd5f2506bf2f41b023392c945312e5a1a3eb819 -- numpy/lib/tests/test_index_tricks.py
