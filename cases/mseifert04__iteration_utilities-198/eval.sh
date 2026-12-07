#!/bin/bash
set -uo pipefail
ulimit -c 0

fail() {
    printf '%s\n' '>>>>> Tests Errored' "$1" >&2
    exit 2
}

cd /testbed || fail 'Cannot enter /testbed'
[[ "$(git rev-parse HEAD)" == "d12877a91ada393525ad5209edb88da491792646" ]] || fail 'Unexpected Base commit'
git checkout d12877a91ada393525ad5209edb88da491792646 -- tests/helper_cls.py tests/test_accumulate.py tests/test_clamp.py tests/test_grouper.py tests/test_intersperse.py tests/test_merge.py tests/test_replicate.py tests/test_roundrobin.py tests/test_sideeffects.py tests/test_successive.py || fail 'Test file restoration failed'
git apply --whitespace=nowarn - <<'EOF_114329324912' || fail 'Test patch application failed'
diff --git a/tests/helper_cls.py b/tests/helper_cls.py
index 1cca239..4ad89f1 100644
--- a/tests/helper_cls.py
+++ b/tests/helper_cls.py
@@ -3,7 +3,6 @@
 # Built-ins
 import itertools
 import operator
-import sys
 
 # This module
 import iteration_utilities
@@ -113,8 +112,6 @@ class OverflowLengthHint(object):
     Should be used together with sys.maxsize so it works on 32bit and 64bit
     builds.
     """
-    maxsize = sys.maxsize
-
     def __init__(self, it, length_hint):
         self.it = iter(it)
         self.lh = length_hint
diff --git a/tests/test_accumulate.py b/tests/test_accumulate.py
index 2b3e006..936d4dc 100644
--- a/tests/test_accumulate.py
+++ b/tests/test_accumulate.py
@@ -4,6 +4,7 @@
 from __future__ import absolute_import, division, print_function
 import operator
 import pickle
+import sys
 
 # 3rd party
 import pytest
@@ -12,7 +13,8 @@ import pytest
 import iteration_utilities
 
 # Test helper
-from helper_cls import T, toT, failingTIterator
+from helper_cls import (
+    T, toT, failingTIterator, FailLengthHint, OverflowLengthHint)
 from helper_funcs import iterator_copy
 from helper_leak import memory_leak_decorator
 
@@ -177,3 +179,31 @@ def test_accumulate_lengthhint1():
     assert operator.length_hint(it) == 1
     next(it)
     assert operator.length_hint(it) == 0
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_accumulate_lengthhint_failure1():
+    f_it = FailLengthHint(toT([1, 2, 3]))
+    acc = accumulate(f_it)
+    with pytest.raises(ValueError) as exc:
+        operator.length_hint(acc)
+    assert 'length_hint failed' in str(exc)
+
+    with pytest.raises(ValueError) as exc:
+        list(acc)
+    assert 'length_hint failed' in str(exc)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_accumulate_lengthhint_failure2():
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize + 1)
+    acc = accumulate(of_it)
+    with pytest.raises(OverflowError):
+        operator.length_hint(acc)
+
+    with pytest.raises(OverflowError):
+        list(acc)
diff --git a/tests/test_clamp.py b/tests/test_clamp.py
index 5eb56e7..1591b87 100644
--- a/tests/test_clamp.py
+++ b/tests/test_clamp.py
@@ -4,6 +4,7 @@
 from __future__ import absolute_import, division, print_function
 import operator
 import pickle
+import sys
 
 # 3rd party
 import pytest
@@ -12,7 +13,8 @@ import pytest
 import iteration_utilities
 
 # Test helper
-from helper_cls import T, toT, failingTIterator
+from helper_cls import (
+    T, toT, failingTIterator, FailLengthHint, OverflowLengthHint)
 from helper_funcs import iterator_copy
 from helper_leak import memory_leak_decorator
 
@@ -264,3 +266,31 @@ def test_clamp_lengthhint3():
     # Only works if "remove=False", otherwise the length-hint simply returns 0.
     it = clamp(toT(range(5)), low=T(2), high=T(5), remove=True)
     assert operator.length_hint(it) == 0
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_clamp_lengthhint_failure1():
+    f_it = FailLengthHint(toT([1, 2, 3]))
+    it = clamp(f_it)
+    with pytest.raises(ValueError) as exc:
+        operator.length_hint(it)
+    assert 'length_hint failed' in str(exc)
+
+    with pytest.raises(ValueError) as exc:
+        list(it)
+    assert 'length_hint failed' in str(exc)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_clamp_lengthhint_failure2():
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize + 1)
+    it = clamp(of_it)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
diff --git a/tests/test_grouper.py b/tests/test_grouper.py
index 6ba94b1..b5ea26d 100644
--- a/tests/test_grouper.py
+++ b/tests/test_grouper.py
@@ -4,6 +4,7 @@
 from __future__ import absolute_import, division, print_function
 import operator
 import pickle
+import sys
 
 # 3rd party
 import pytest
@@ -13,7 +14,8 @@ import iteration_utilities
 
 # Test helper
 import helper_funcs
-from helper_cls import T, toT, failingTIterator
+from helper_cls import (
+    T, toT, failingTIterator, FailLengthHint, OverflowLengthHint)
 from helper_leak import memory_leak_decorator
 
 
@@ -268,3 +270,31 @@ def test_grouper_lengthhint1():
                                         2, fillvalue=None)) == 3
     assert operator.length_hint(grouper([1, 2, 3, 4, 5, 6],
                                         2, fillvalue=None)) == 3
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_grouper_lengthhint_failure1():
+    f_it = FailLengthHint(toT([1, 2, 3]))
+    it = grouper(f_it, 2)
+    with pytest.raises(ValueError) as exc:
+        operator.length_hint(it)
+    assert 'length_hint failed' in str(exc)
+
+    with pytest.raises(ValueError) as exc:
+        list(it)
+    assert 'length_hint failed' in str(exc)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_grouper_lengthhint_failure2():
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize + 1)
+    it = grouper(of_it, 2)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
diff --git a/tests/test_intersperse.py b/tests/test_intersperse.py
index 329e78b..25257a2 100644
--- a/tests/test_intersperse.py
+++ b/tests/test_intersperse.py
@@ -4,6 +4,7 @@
 from __future__ import absolute_import, division, print_function
 import operator
 import pickle
+import sys
 
 # 3rd party
 import pytest
@@ -13,7 +14,8 @@ import iteration_utilities
 
 # Test helper
 import helper_funcs
-from helper_cls import T, toT, failingTIterator
+from helper_cls import (
+    T, toT, failingTIterator, FailLengthHint, OverflowLengthHint)
 from helper_leak import memory_leak_decorator
 
 
@@ -143,3 +145,49 @@ def test_intersperse_lengthhint1():
     assert operator.length_hint(it) == 1
     next(it)
     assert operator.length_hint(it) == 0
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_intersperse_lengthhint_failure1():
+    f_it = FailLengthHint(toT([1, 2, 3]))
+    it = intersperse(f_it, 2)
+    with pytest.raises(ValueError) as exc:
+        operator.length_hint(it)
+    assert 'length_hint failed' in str(exc)
+
+    with pytest.raises(ValueError) as exc:
+        list(it)
+    assert 'length_hint failed' in str(exc)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_intersperse_lengthhint_failure2():
+    # This is the easy way to overflow the length_hint: If the iterable itself
+    # has a length_hint > sys.maxsize
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize + 1)
+    it = intersperse(of_it, 2)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_intersperse_lengthhint_failure3():
+    # The length_hint method multiplies the length_hint of the iterable with
+    # 2 (and adds/subtracts 1) so it's actually possible to have overflow even
+    # if the length of the iterable doesn't trigger the overflow!
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize)
+    it = intersperse(of_it, 2)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
diff --git a/tests/test_merge.py b/tests/test_merge.py
index eb07236..4ffe408 100644
--- a/tests/test_merge.py
+++ b/tests/test_merge.py
@@ -5,6 +5,7 @@ from __future__ import absolute_import, division, print_function
 import itertools
 import operator
 import pickle
+import sys
 
 # 3rd party
 import pytest
@@ -14,7 +15,8 @@ import iteration_utilities
 
 # Test helper
 import helper_funcs
-from helper_cls import T, toT, failingTIterator
+from helper_cls import (
+    T, toT, failingTIterator, FailLengthHint, OverflowLengthHint)
 from helper_leak import memory_leak_decorator
 
 
@@ -431,3 +433,81 @@ def test_merge_lengthhint1():
     assert operator.length_hint(it) == 1
     next(it)
     assert operator.length_hint(it) == 0
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_merge_lengthhint_failure1():
+    f_it = FailLengthHint(toT([1, 2, 3]))
+    it = merge(f_it)
+    with pytest.raises(ValueError) as exc:
+        operator.length_hint(it)
+    assert 'length_hint failed' in str(exc)
+
+    with pytest.raises(ValueError) as exc:
+        list(it)
+    assert 'length_hint failed' in str(exc)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_merge_lengthhint_failure2():
+    # This is the easy way to overflow the length_hint: If the iterable itself
+    # has a length_hint > sys.maxsize
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize + 1)
+    it = merge(of_it)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_merge_lengthhint_failure3():
+    # Like the test case above but this time we take one item because
+    # internally an unstarted "merge" and started "merge" are treated
+    # differently
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize + 1)
+    it = merge(of_it)
+    next(it)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_merge_lengthhint_failure4():
+    # Overflow could also happen when adding length_hints that individually are
+    # below the sys.maxsize
+    # In this case we have 3 + sys.maxsize
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize)
+    it = merge(toT([1, 2, 3]), of_it)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_merge_lengthhint_failure5():
+    # Like the test above but this time with a "started" merge
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize)
+    it = merge(toT([1, 2, 3]), of_it)
+    next(it)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
diff --git a/tests/test_replicate.py b/tests/test_replicate.py
index 8170548..59bea48 100644
--- a/tests/test_replicate.py
+++ b/tests/test_replicate.py
@@ -4,6 +4,7 @@
 from __future__ import absolute_import, division, print_function
 import operator
 import pickle
+import sys
 
 # 3rd party
 import pytest
@@ -155,7 +156,8 @@ def test_replicate_lengthhint1():
                    reason='length does not work before Python 3.4')
 @memory_leak_decorator(collect=True)
 def test_replicate_failure_lengthhint1():
-    it = replicate(FailLengthHint(toT([1, 2, 3])), 3)
+    f_it = FailLengthHint(toT([1, 2, 3]))
+    it = replicate(f_it, 3)
     with pytest.raises(ValueError) as exc:
         operator.length_hint(it)
     assert 'length_hint failed' in str(exc)
@@ -170,7 +172,46 @@ def test_replicate_failure_lengthhint1():
 @memory_leak_decorator(collect=True)
 def test_replicate_failure_lengthhint2():
     # This only checks for overflow if the length_hint is above PY_SSIZE_T_MAX
-    of_it = OverflowLengthHint(toT([1, 2, 3]), OverflowLengthHint.maxsize + 1)
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize + 1)
     it = replicate(of_it, 3)
     with pytest.raises(OverflowError):
         operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_replicate_failure_lengthhint3():
+    # It is also possible that the length_hint overflows when the length is
+    # below maxsize but "times * length" is above maxsize.
+    # In this case length = maxsize / 2 but times = 3
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize // 2)
+    it = replicate(of_it, 3)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_replicate_failure_lengthhint4():
+    # There is also the possibility that "length * times" does not overflow
+    # but adding the "times - timescurrent" afterwards will overflow.
+    # That's a bit tricky, but it seems that ((2**x-1) // 10) * 10 + 9 > 2**x-1
+    # is true for x=15, 31, 63 and 127 so it's possible by setting the times to
+    # 10 and the length to sys.maxsize // 10. The 9 are because the first item
+    # is already popped and should be replicated 9 more times.
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize // 10)
+    it = replicate(of_it, 10)
+    next(it)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
diff --git a/tests/test_roundrobin.py b/tests/test_roundrobin.py
index 931db29..016caa9 100644
--- a/tests/test_roundrobin.py
+++ b/tests/test_roundrobin.py
@@ -5,6 +5,7 @@ from __future__ import absolute_import, division, print_function
 import itertools
 import operator
 import pickle
+import sys
 
 # 3rd party
 import pytest
@@ -14,7 +15,8 @@ import iteration_utilities
 
 # Test helper
 import helper_funcs
-from helper_cls import T, toT, failingTIterator
+from helper_cls import (
+    T, toT, failingTIterator, FailLengthHint, OverflowLengthHint)
 from helper_leak import memory_leak_decorator
 
 
@@ -208,3 +210,48 @@ def test_roundrobin_lengthhint1():
     assert operator.length_hint(it) == 1
     next(it)
     assert operator.length_hint(it) == 0
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_roundrobin_failure_lengthhint1():
+    f_it = FailLengthHint(toT([1, 2, 3]))
+    it = roundrobin(f_it)
+    with pytest.raises(ValueError) as exc:
+        operator.length_hint(it)
+    assert 'length_hint failed' in str(exc)
+
+    with pytest.raises(ValueError) as exc:
+        list(it)
+    assert 'length_hint failed' in str(exc)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_roundrobin_failure_lengthhint2():
+    # This only checks for overflow if the length_hint is above PY_SSIZE_T_MAX
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize + 1)
+    it = roundrobin(of_it)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_roundrobin_failure_lengthhint3():
+    # Check if by adding the different lengths it could lead to overflow.
+    # We use two iterables both with sys.maxsize length.
+    it1 = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize)
+    it2 = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize)
+    it = roundrobin(it1, it2)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
diff --git a/tests/test_sideeffects.py b/tests/test_sideeffects.py
index b55bfed..ae7ce71 100644
--- a/tests/test_sideeffects.py
+++ b/tests/test_sideeffects.py
@@ -4,6 +4,7 @@
 from __future__ import absolute_import, division, print_function
 import operator
 import pickle
+import sys
 
 # 3rd party
 import pytest
@@ -13,7 +14,8 @@ import iteration_utilities
 
 # Test helper
 import helper_funcs
-from helper_cls import T, toT, failingTIterator
+from helper_cls import (
+    T, toT, failingTIterator, FailLengthHint, OverflowLengthHint)
 from helper_leak import memory_leak_decorator
 
 
@@ -304,7 +306,7 @@ def test_sideeffects_pickle6():
                    reason='length does not work before Python 3.4')
 @memory_leak_decorator()
 def test_sideeffects_lengthhint1():
-    it = sideeffects([1, 2, 3, 4, 5, 6], lambda x: None)
+    it = sideeffects([1, 2, 3, 4, 5, 6], return_None)
     assert operator.length_hint(it) == 6
     next(it)
     assert operator.length_hint(it) == 5
@@ -318,3 +320,32 @@ def test_sideeffects_lengthhint1():
     assert operator.length_hint(it) == 1
     next(it)
     assert operator.length_hint(it) == 0
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_sideeffects_failure_lengthhint1():
+    f_it = FailLengthHint(toT([1, 2, 3]))
+    it = sideeffects(f_it, return_None)
+    with pytest.raises(ValueError) as exc:
+        operator.length_hint(it)
+    assert 'length_hint failed' in str(exc)
+
+    with pytest.raises(ValueError) as exc:
+        list(it)
+    assert 'length_hint failed' in str(exc)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_sideeffects_failure_lengthhint2():
+    # This only checks for overflow if the length_hint is above PY_SSIZE_T_MAX
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize + 1)
+    it = sideeffects(of_it, return_None)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
diff --git a/tests/test_successive.py b/tests/test_successive.py
index 9cc91cf..6bf5324 100644
--- a/tests/test_successive.py
+++ b/tests/test_successive.py
@@ -4,6 +4,7 @@
 from __future__ import absolute_import, division, print_function
 import operator
 import pickle
+import sys
 
 # 3rd party
 import pytest
@@ -13,7 +14,8 @@ import iteration_utilities
 
 # Test helper
 import helper_funcs
-from helper_cls import T, toT, failingTIterator
+from helper_cls import (
+    T, toT, failingTIterator, FailLengthHint, OverflowLengthHint)
 from helper_leak import memory_leak_decorator
 
 
@@ -172,3 +174,34 @@ def test_successive_lengthhint1():
 @memory_leak_decorator()
 def test_successive_lengthhint2():
     assert operator.length_hint(successive([0]*6, 11)) == 0
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_successive_failure_lengthhint1():
+    f_it = FailLengthHint(toT([1, 2, 3]))
+    it = successive(f_it)
+    with pytest.raises(ValueError) as exc:
+        operator.length_hint(it)
+    assert 'length_hint failed' in str(exc)
+
+    with pytest.raises(ValueError) as exc:
+        list(it)
+    assert 'length_hint failed' in str(exc)
+
+
+@pytest.mark.xfail(not iteration_utilities.GE_PY34,
+                   reason='length does not work before Python 3.4')
+@memory_leak_decorator(collect=True)
+def test_successive_failure_lengthhint2():
+    # This only checks for overflow if the length_hint is above PY_SSIZE_T_MAX.
+    # In theory that would be possible because with times the length would be
+    # shorter but "length_hint" throws the exception so we propagate it.
+    of_it = OverflowLengthHint(toT([1, 2, 3]), sys.maxsize + 1)
+    it = successive(of_it)
+    with pytest.raises(OverflowError):
+        operator.length_hint(it)
+
+    with pytest.raises(OverflowError):
+        list(it)
EOF_114329324912

python setup.py build_ext --inplace --force || fail 'Project build failed'
set +x
printf '%s\n' '>>>>> Start Test Output'
python -c 'import pytest, sys; str(pytest.raises(ValueError, int, "x")); sys.exit(pytest.main(sys.argv[1:]))' -v --color=no \
    tests/test_accumulate.py::test_accumulate_empty1 \
    tests/test_accumulate.py::test_accumulate_normal1 \
    tests/test_accumulate.py::test_accumulate_normal2 \
    tests/test_accumulate.py::test_accumulate_lengthhint_failure1 \
    tests/test_accumulate.py::test_accumulate_lengthhint_failure2 \
    tests/test_clamp.py::test_clamp_lengthhint_failure1 \
    tests/test_clamp.py::test_clamp_lengthhint_failure2 \
    tests/test_grouper.py::test_grouper_lengthhint_failure1 \
    tests/test_grouper.py::test_grouper_lengthhint_failure2 \
    tests/test_intersperse.py::test_intersperse_lengthhint_failure1 \
    tests/test_intersperse.py::test_intersperse_lengthhint_failure2 \
    tests/test_intersperse.py::test_intersperse_lengthhint_failure3 \
    tests/test_merge.py::test_merge_lengthhint_failure1 \
    tests/test_merge.py::test_merge_lengthhint_failure2 \
    tests/test_merge.py::test_merge_lengthhint_failure3 \
    tests/test_merge.py::test_merge_lengthhint_failure4 \
    tests/test_merge.py::test_merge_lengthhint_failure5 \
    tests/test_replicate.py::test_replicate_failure_lengthhint3 \
    tests/test_replicate.py::test_replicate_failure_lengthhint4 \
    tests/test_roundrobin.py::test_roundrobin_failure_lengthhint1 \
    tests/test_roundrobin.py::test_roundrobin_failure_lengthhint2 \
    tests/test_roundrobin.py::test_roundrobin_failure_lengthhint3 \
    tests/test_sideeffects.py::test_sideeffects_failure_lengthhint1 \
    tests/test_sideeffects.py::test_sideeffects_failure_lengthhint2 \
    tests/test_successive.py::test_successive_failure_lengthhint1 \
    tests/test_successive.py::test_successive_failure_lengthhint2 2>&1 | sed -E 's/ <- [^ ]+ (PASSED|FAILED|ERROR|SKIPPED)/ \1/'
test_status=$?
# SWE-bench records the status of the command immediately before the end marker.
(exit "$test_status")
printf '%s\n' '>>>>> End Test Output'
git checkout d12877a91ada393525ad5209edb88da491792646 -- tests/helper_cls.py tests/test_accumulate.py tests/test_clamp.py tests/test_grouper.py tests/test_intersperse.py tests/test_merge.py tests/test_replicate.py tests/test_roundrobin.py tests/test_sideeffects.py tests/test_successive.py || fail 'Test file restoration failed'
exit "$test_status"
