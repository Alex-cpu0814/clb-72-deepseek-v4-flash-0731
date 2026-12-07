#!/bin/bash
set -uo pipefail
ulimit -c 0

fail() {
    printf '%s\n' '>>>>> Tests Errored' "$1" >&2
    exit 2
}

cd /testbed || fail 'Cannot enter /testbed'
[[ "$(git rev-parse HEAD)" == "601cb7b800e42cc07e666582990a1328584f3591" ]] || fail 'Unexpected Base commit'
git checkout 601cb7b800e42cc07e666582990a1328584f3591 -- tests/test_deepflatten.py || fail 'Test file restoration failed'
git apply --whitespace=nowarn - <<'EOF_114329324912' || fail 'Test patch application failed'
diff --git a/tests/test_deepflatten.py b/tests/test_deepflatten.py
index 51cef3f..2ea4437 100644
--- a/tests/test_deepflatten.py
+++ b/tests/test_deepflatten.py
@@ -1,5 +1,6 @@
 # Built-ins
 from __future__ import absolute_import, division, print_function
+import copy
 import pickle
 
 # 3rd party
@@ -192,6 +193,68 @@ def test_deepflatten_failure8():
     assert next(df, nothing) is nothing
 
 
+@memory_leak_decorator(collect=True)
+def test_deepflatten_failure9():
+    # trying to copy a deepflatten iterator
+    df = deepflatten(toT([1, 2, 3, 4]))
+    with pytest.raises(TypeError):
+        copy.copy(df)
+
+    # The broken behaviour was:
+    # i = deepflatten([toT(range(5))])
+    # advance the iterator so it's one level deep
+    # next(i)
+    # makes a shallow copy (thinks it is one level deep)
+    # j = copy.copy(i)
+    # exhaust the original
+    # list(i)
+    # trying to access the copy segfaults because the one-level deep
+    # item is set to None!
+    # list(j)
+
+
+@memory_leak_decorator(collect=True)
+def test_deepflatten_failure10():
+    # using __setstate__ to pass in an invalid iteratorlist
+    df = deepflatten(toT([1, 2, 3, 4]))
+    with pytest.raises(TypeError) as exc:
+        df.__setstate__(({'a', 'b', 'c'}, 0, 0))
+    assert 'iteratorlist' in str(exc)
+    # Broken behaviour was:
+    # i = deepflatten([list(range(5))])
+    # state = ({'a', 'b', 'c'}, 0, 0)
+    # i.__setstate__(state)
+    # next(i)
+
+
+@memory_leak_decorator(collect=True)
+def test_deepflatten_failure11():
+    # using __setstate__ to pass in an invalid iteratorlist (not iterator
+    # inside)
+    df = deepflatten(toT([1, 2, 3, 4]))
+    with pytest.raises(TypeError) as exc:
+        df.__setstate__(([set(toT([1, 2, 3, 4]))], 0, 0))
+    assert 'iteratorlist' in str(exc)
+
+
+@memory_leak_decorator(collect=True)
+def test_deepflatten_failure12():
+    # using __setstate__ to pass in an invalid currentdepth (too low)
+    df = deepflatten(toT([1, 2, 3, 4]))
+    with pytest.raises(ValueError) as exc:
+        df.__setstate__(([iter(toT([1, 2, 3, 4]))], -3, 0))
+    assert 'currentdepth' in str(exc)
+
+
+@memory_leak_decorator(collect=True)
+def test_deepflatten_failure13():
+    # using __setstate__ to pass in an invalid currentdepth (too high)
+    df = deepflatten(toT([1, 2, 3, 4]))
+    with pytest.raises(ValueError) as exc:
+        df.__setstate__(([iter(toT([1, 2, 3, 4]))], 5, 0))
+    assert 'currentdepth' in str(exc)
+
+
 @pytest.mark.xfail(iteration_utilities.EQ_PY2,
                    reason='pickle does not work on Python 2')
 @memory_leak_decorator(offset=1)
EOF_114329324912

python setup.py build_ext --inplace --force || fail 'Project build failed'
set +x
printf '%s\n' '>>>>> Start Test Output'
python -c 'import pytest, sys; str(pytest.raises(ValueError, int, "x")); sys.exit(pytest.main(sys.argv[1:]))' -v --color=no \
    tests/test_deepflatten.py::test_deepflatten_empty1 \
    tests/test_deepflatten.py::test_deepflatten_normal1 \
    tests/test_deepflatten.py::test_deepflatten_normal2 \
    tests/test_deepflatten.py::test_deepflatten_failure9 \
    tests/test_deepflatten.py::test_deepflatten_failure10 \
    tests/test_deepflatten.py::test_deepflatten_failure11 \
    tests/test_deepflatten.py::test_deepflatten_failure12 \
    tests/test_deepflatten.py::test_deepflatten_failure13 2>&1 | sed -E 's/ <- [^ ]+ (PASSED|FAILED|ERROR|SKIPPED)/ \1/'
test_status=$?
# SWE-bench records the status of the command immediately before the end marker.
(exit "$test_status")
printf '%s\n' '>>>>> End Test Output'
git checkout 601cb7b800e42cc07e666582990a1328584f3591 -- tests/test_deepflatten.py || fail 'Test file restoration failed'
exit "$test_status"
