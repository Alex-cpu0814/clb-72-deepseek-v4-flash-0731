#!/bin/bash
set -uo pipefail
ulimit -c 0

fail() {
    printf '%s\n' '>>>>> Tests Errored' "$1" >&2
    exit 2
}

cd /testbed || fail 'Cannot enter /testbed'
[[ "$(git rev-parse HEAD)" == "479d40e12706983a298386df09d9e2a95e04e158" ]] || fail 'Unexpected Base commit'
git checkout 479d40e12706983a298386df09d9e2a95e04e158 -- tests/helper_cls.py tests/test_deepflatten.py || fail 'Test file restoration failed'
git apply --whitespace=nowarn - <<'EOF_114329324912' || fail 'Test patch application failed'
diff --git a/tests/helper_cls.py b/tests/helper_cls.py
index 54e0081..6b64b54 100644
--- a/tests/helper_cls.py
+++ b/tests/helper_cls.py
@@ -1,6 +1,7 @@
 # Licensed under Apache License Version 2.0 - see LICENSE
 
 # Built-ins
+import abc
 import operator
 import itertools
 
@@ -92,3 +93,21 @@ def failingTIterator(offset=0, repeats=1):
         return itertools.chain([T(1) for _ in range(offset)], it)
     else:
         return it
+
+
+if iteration_utilities.EQ_PY2:
+    exec("""
+class FailingIsinstanceClass:
+    __metaclass__ = abc.ABCMeta
+
+    @classmethod
+    def __subclasshook__(cls, C):
+        raise TypeError('isinstance failed')
+""")
+else:
+    exec("""
+class FailingIsinstanceClass(metaclass=abc.ABCMeta):
+    @classmethod
+    def __subclasshook__(cls, C):
+        raise TypeError('isinstance failed')
+""")
diff --git a/tests/test_deepflatten.py b/tests/test_deepflatten.py
index 32c2ad7..a3508d5 100644
--- a/tests/test_deepflatten.py
+++ b/tests/test_deepflatten.py
@@ -12,7 +12,7 @@ import iteration_utilities
 
 # Test helper
 import helper_funcs
-from helper_cls import T, toT, failingTIterator
+from helper_cls import T, toT, failingTIterator, FailingIsinstanceClass
 from helper_leak import memory_leak_decorator
 
 
@@ -208,6 +208,24 @@ def test_deepflatten_failure8():
     assert next(df, nothing) is nothing
 
 
+@memory_leak_decorator(collect=True)
+def test_deepflatten_failure9():
+    # Check that everyting is working even if isinstance fails
+    df = deepflatten(toT([1, 2, 3, 4]), types=FailingIsinstanceClass)
+    with pytest.raises(TypeError) as exc:
+        list(df)
+    assert 'isinstance failed' in str(exc)
+
+
+@memory_leak_decorator(collect=True)
+def test_deepflatten_failure10():
+    # Check that everyting is working even if isinstance fails
+    df = deepflatten(toT([1, 2, 3, 4]), ignore=FailingIsinstanceClass)
+    with pytest.raises(TypeError) as exc:
+        list(df)
+    assert 'isinstance failed' in str(exc)
+
+
 @memory_leak_decorator(collect=True)
 def test_deepflatten_copy1():
     helper_funcs.iterator_copy(deepflatten(toT([1, 2, 3, 4])))
EOF_114329324912

python setup.py build_ext --inplace --force || fail 'Project build failed'
set +x
printf '%s\n' '>>>>> Start Test Output'
python -c 'import pytest, sys; str(pytest.raises(ValueError, int, "x")); sys.exit(pytest.main(sys.argv[1:]))' -v --color=no \
    tests/test_deepflatten.py::test_deepflatten_empty1 \
    tests/test_deepflatten.py::test_deepflatten_attributes1 \
    tests/test_deepflatten.py::test_deepflatten_normal1 \
    tests/test_deepflatten.py::test_deepflatten_failure9 \
    tests/test_deepflatten.py::test_deepflatten_failure10 2>&1 | sed -E 's/ <- [^ ]+ (PASSED|FAILED|ERROR|SKIPPED)/ \1/'
test_status=$?
# SWE-bench records the status of the command immediately before the end marker.
(exit "$test_status")
printf '%s\n' '>>>>> End Test Output'
git checkout 479d40e12706983a298386df09d9e2a95e04e158 -- tests/helper_cls.py tests/test_deepflatten.py || fail 'Test file restoration failed'
exit "$test_status"
