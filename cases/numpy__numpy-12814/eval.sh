#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 70b773e4015b4fbb61bc1f7bdffc9cc789d58e94
git checkout 70b773e4015b4fbb61bc1f7bdffc9cc789d58e94 -- numpy/core/tests/test_multiarray.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/numpy/core/tests/test_multiarray.py b/numpy/core/tests/test_multiarray.py
index 77534c1..241f8e4 100644
--- a/numpy/core/tests/test_multiarray.py
+++ b/numpy/core/tests/test_multiarray.py
@@ -7729,6 +7729,8 @@ class TestWritebackIfCopy(object):
         # uses arr_insert
         np.place(a, a>2, [44, 55])
         assert_equal(a, np.array([[0, 44], [1, 55], [2, 44]]))
+        # hit one of the failing paths
+        assert_raises(ValueError, np.place, a, a>20, [])
 
     def test_put_noncontiguous(self):
         a = np.arange(6).reshape(2,3).T # force non-c-contiguous
EOF_114329324912
: '>>>>> Start Test Output'
(ulimit -c 0 && python3.8-dbg runtests.py -j 4 \
    -t numpy/core/tests/test_multiarray.py::TestWritebackIfCopy::test_put_noncontiguous \
    -t numpy/core/tests/test_multiarray.py::TestWritebackIfCopy::test_putmask_noncontiguous \
    -t numpy/core/tests/test_multiarray.py::TestWritebackIfCopy::test_insert_noncontiguous \
    -- --forked -vv -o markers=slow --color=no -o console_output_style=classic 2>&1) | cat
: '>>>>> End Test Output'
git checkout 70b773e4015b4fbb61bc1f7bdffc9cc789d58e94 -- numpy/core/tests/test_multiarray.py
