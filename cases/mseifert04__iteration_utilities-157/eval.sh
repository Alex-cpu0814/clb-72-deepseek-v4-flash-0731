#!/bin/bash
set -uo pipefail
ulimit -c 0

fail() {
    printf '%s\n' '>>>>> Tests Errored' "$1" >&2
    exit 2
}

cd /testbed || fail 'Cannot enter /testbed'
[[ "$(git rev-parse HEAD)" == "914d2f8b38c3650f339f76531381d84c84162eaa" ]] || fail 'Unexpected Base commit'
git checkout 914d2f8b38c3650f339f76531381d84c84162eaa -- tests/test_itemidxkey.py tests/test_seen.py || fail 'Test file restoration failed'
git apply --whitespace=nowarn - <<'EOF_114329324912' || fail 'Test patch application failed'
diff --git a/tests/test_itemidxkey.py b/tests/test_itemidxkey.py
index 1044b23..72ad635 100644
--- a/tests/test_itemidxkey.py
+++ b/tests/test_itemidxkey.py
@@ -17,12 +17,20 @@ ItemIdxKey = iteration_utilities.ItemIdxKey
 
 
 @memory_leak_decorator()
-def test_itemidxkey_repr():
+def test_itemidxkey_repr1():
     # Just make sure the representation does not fail.
     assert repr(ItemIdxKey(T(10), 2))
     assert repr(ItemIdxKey(T(10), 2, T(10)))
 
 
+@memory_leak_decorator(collect=True)
+def test_itemidxkey_repr2():
+    # Just make sure the representation does not fail.
+    iik = ItemIdxKey(10, 2)
+    iik.item = [iik]
+    assert repr(iik) == 'ItemIdxKey(item=[ItemIdxKey(...)], idx=2)'
+
+
 @memory_leak_decorator(collect=True)
 def test_itemidxkey_failure1():
     # Too few arguments
diff --git a/tests/test_seen.py b/tests/test_seen.py
index 82a9c41..4e970ee 100644
--- a/tests/test_seen.py
+++ b/tests/test_seen.py
@@ -1,6 +1,5 @@
 # Built-ins
 from __future__ import absolute_import, division, print_function
-import pickle
 
 # 3rd party
 import pytest
@@ -139,8 +138,10 @@ def test_seen_cmpfailure1():
     class HashButNoEq(object):
         def __init__(self, val):
             self.val = val
+
         def __hash__(self):
             return 1
+
         def __eq__(self, other):
             raise ValueError('bad class')
     s1 = Seen({HashButNoEq(1)})
@@ -158,8 +159,10 @@ def test_seen_cmpfailure2():
     class HashButNoEq(object):
         def __init__(self, val):
             self.val = val
+
         def __hash__(self):
             return 1
+
         def __eq__(self, other):
             raise ValueError('bad class')
     s1 = Seen(set(), [HashButNoEq(1)])
@@ -205,6 +208,18 @@ def test_seen_repr0():
     assert repr(Seen(set(), [T(1)]))
 
 
+@memory_leak_decorator(collect=True)
+def test_seen_repr1():
+    # check that even though it can't be immediatly set that recursive
+    # representations are catched
+    s = Seen()
+    s.contains_add([s])
+    if iteration_utilities.EQ_PY2:
+        assert repr(s) == 'Seen(set([]), seenlist=[[Seen(...)]])'
+    else:
+        assert repr(s) == 'Seen(set(), seenlist=[[Seen(...)]])'
+
+
 @memory_leak_decorator()
 def test_seen_contains0():
     x = Seen()
@@ -233,6 +248,7 @@ def test_seen_contains_failure2():
     class NoHashNoEq():
         def __hash__(self):
             raise TypeError('cannot be hashed')
+
         def __eq__(self, other):
             raise ValueError('bad class')
 
@@ -271,6 +287,7 @@ def test_seen_containsadd_failure2():
     class NoHashNoEq():
         def __hash__(self):
             raise TypeError('cannot be hashed')
+
         def __eq__(self, other):
             raise ValueError('bad class')
 
EOF_114329324912

python setup.py build_ext --inplace --force || fail 'Project build failed'
set +x
printf '%s\n' '>>>>> Start Test Output'
python -c 'import pytest, sys; str(pytest.raises(ValueError, int, "x")); sys.exit(pytest.main(sys.argv[1:]))' -v --color=no \
    tests/test_itemidxkey.py::test_itemidxkey_repr1 \
    tests/test_itemidxkey.py::test_itemidxkey_failure1 \
    tests/test_itemidxkey.py::test_itemidxkey_failure2 \
    tests/test_itemidxkey.py::test_itemidxkey_repr2 \
    tests/test_seen.py::test_seen_repr1 2>&1 | sed -E 's/ <- [^ ]+ (PASSED|FAILED|ERROR|SKIPPED)/ \1/'
test_status=$?
# SWE-bench records the status of the command immediately before the end marker.
(exit "$test_status")
printf '%s\n' '>>>>> End Test Output'
git checkout 914d2f8b38c3650f339f76531381d84c84162eaa -- tests/test_itemidxkey.py tests/test_seen.py || fail 'Test file restoration failed'
exit "$test_status"
