#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff e13278e712ac33c6110b5d48a8da0acfa7768b71
git checkout e13278e712ac33c6110b5d48a8da0acfa7768b71 -- scipy/interpolate/tests/test_fitpack.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/scipy/interpolate/tests/test_fitpack.py b/scipy/interpolate/tests/test_fitpack.py
index 7b90c36..c2179a4 100644
--- a/scipy/interpolate/tests/test_fitpack.py
+++ b/scipy/interpolate/tests/test_fitpack.py
@@ -459,6 +459,19 @@ def test_splev_der_k():
     assert_allclose(splev(x, (t, c, k), k), splev(x, tck2))
 
 
+def test_splprep_segfault():
+    # regression test for gh-3847: splprep segfaults if knots are specified
+    # for task=-1
+    t = np.arange(0, 1.1, 0.1)
+    x = np.sin(2*np.pi*t)
+    y = np.cos(2*np.pi*t)
+    tck, u = interpolate.splprep([x, y], s=0)
+    unew = np.arange(0, 1.01, 0.01)
+
+    uknots = tck[0]  # using the knots from the previous fitting
+    tck, u = interpolate.splprep([x, y], task=-1, t=uknots)  # here is the crash
+
+
 def test_bisplev_integer_overflow():
     np.random.seed(1)
 
EOF_114329324912
python setup.py build_ext --inplace -j 4 || exit 2
: '>>>>> Start Test Output'
(python -m pytest --forked -vv --color=no -o console_output_style=classic \
    scipy/interpolate/tests/test_fitpack.py::test_dblint \
    scipy/interpolate/tests/test_fitpack.py::test_splev_der_k \
    scipy/interpolate/tests/test_fitpack.py::test_splprep_segfault) | cat
: '>>>>> End Test Output'
git checkout e13278e712ac33c6110b5d48a8da0acfa7768b71 -- scipy/interpolate/tests/test_fitpack.py
