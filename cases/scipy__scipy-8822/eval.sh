#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 9529e47630be8f2345fd3d54302f248ce309d8cd
git checkout 9529e47630be8f2345fd3d54302f248ce309d8cd -- scipy/integrate/tests/test_integrate.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/scipy/integrate/tests/test_integrate.py b/scipy/integrate/tests/test_integrate.py
index aa8620e..22d5bba 100644
--- a/scipy/integrate/tests/test_integrate.py
+++ b/scipy/integrate/tests/test_integrate.py
@@ -805,3 +805,31 @@ def test_odeint_bad_shapes():
     # shape of array returned by badjac(x, t) is not correct.
     assert_raises(RuntimeError, odeint, sys1, [10, 10], [0, 1], Dfun=badjac)
 
+
+def test_repeated_t_values():
+    """Regression test for gh-8217."""
+
+    def func(x, t):
+        return -0.25*x
+
+    t = np.zeros(10)
+    sol = odeint(func, [1.], t)
+    assert_array_equal(sol, np.ones((len(t), 1)))
+
+    tau = 4*np.log(2)
+    t = [0]*9 + [tau, 2*tau, 2*tau, 3*tau]
+    sol = odeint(func, [1, 2], t, rtol=1e-12, atol=1e-12)
+    expected_sol = np.array([[1.0, 2.0]]*9 +
+                            [[0.5, 1.0],
+                             [0.25, 0.5],
+                             [0.25, 0.5],
+                             [0.125, 0.25]])
+    assert_allclose(sol, expected_sol)
+
+    # Edge case: empty t sequence.
+    sol = odeint(func, [1.], [])
+    assert_array_equal(sol, np.array([], dtype=np.float64).reshape((0, 1)))
+
+    # t values are not monotonic.
+    assert_raises(ValueError, odeint, func, [1.], [0, 1, 0.5, 0])
+    assert_raises(ValueError, odeint, func, [1, 2, 3], [0, -1, -2, 3])
EOF_114329324912
python setup.py build_ext --inplace -j 4 || exit 2
: '>>>>> Start Test Output'
(python -m pytest -n 1 -vv --color=no -o console_output_style=classic \
    scipy/integrate/tests/test_integrate.py::test_odeint_trivial_time \
    scipy/integrate/tests/test_integrate.py::test_odeint_bad_shapes \
    scipy/integrate/tests/test_integrate.py::test_repeated_t_values 2>&1 | sed -E 's/^\[gw[0-9]+\] //') | cat
: '>>>>> End Test Output'
git checkout 9529e47630be8f2345fd3d54302f248ce309d8cd -- scipy/integrate/tests/test_integrate.py
