#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 2acfd9851b6a5246e5e5e3faa97c9e728e88f8a9
git checkout 2acfd9851b6a5246e5e5e3faa97c9e728e88f8a9 -- numpy/core/tests/test_multiarray.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/numpy/core/tests/test_multiarray.py b/numpy/core/tests/test_multiarray.py
index c4f1368..bf1fcc7 100644
--- a/numpy/core/tests/test_multiarray.py
+++ b/numpy/core/tests/test_multiarray.py
@@ -2161,6 +2161,8 @@ class TestMethods:
         msg = "Test real searchsorted with nans, side='r'"
         b = a.searchsorted(a, side='r')
         assert_equal(b, np.arange(1, 4), msg)
+        # check keyword arguments
+        a.searchsorted(v=1)
         # check double complex
         a = np.zeros(9, dtype=np.complex128)
         a.real += [0, 0, 1, 1, 0, 1, np.nan, np.nan, np.nan]
EOF_114329324912
: '>>>>> Start Test Output'
(python3.8-dbg runtests.py -j 4 \
    -t numpy/core/tests/test_multiarray.py::TestMethods::test_searchsorted_unicode \
    -t numpy/core/tests/test_multiarray.py::TestMethods::test_searchsorted_with_sorter \
    -t numpy/core/tests/test_multiarray.py::TestMethods::test_searchsorted \
    -- -vv --color=no -o console_output_style=classic 2>&1) | cat
: '>>>>> End Test Output'
git checkout 2acfd9851b6a5246e5e5e3faa97c9e728e88f8a9 -- numpy/core/tests/test_multiarray.py
