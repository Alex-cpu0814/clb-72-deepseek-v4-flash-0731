#!/bin/bash
set -uo pipefail
ulimit -c 0

fail() {
    printf '%s\n' '>>>>> Tests Errored' "$1" >&2
    exit 2
}

cd /testbed || fail 'Cannot enter /testbed'
[[ "$(git rev-parse HEAD)" == "5e2f2df0ba543352ae28d7b4c23d0be1008aebf6" ]] || fail 'Unexpected Base commit'
git checkout 5e2f2df0ba543352ae28d7b4c23d0be1008aebf6 -- tests/helper_funcs.py tests/test_alldistinct.py tests/test_allequal.py tests/test_allisinstance.py tests/test_allmonotone.py tests/test_anyisinstance.py tests/test_argminmax.py tests/test_clamp.py tests/test_count.py tests/test_dotproduct.py tests/test_duplicates.py tests/test_groupedby.py tests/test_grouper.py tests/test_minmax.py tests/test_nth.py tests/test_one.py tests/test_partition.py tests/test_split.py tests/test_starfilter.py tests/test_successive.py || fail 'Test file restoration failed'
git apply --whitespace=nowarn - <<'EOF_114329324912' || fail 'Test patch application failed'
diff --git a/tests/helper_funcs.py b/tests/helper_funcs.py
index f720f7c..79050db 100644
--- a/tests/helper_funcs.py
+++ b/tests/helper_funcs.py
@@ -11,6 +11,7 @@ import pytest
 
 # This module
 import iteration_utilities
+from iteration_utilities._compat import filter
 
 # helper
 from helper_cls import T
@@ -43,6 +44,38 @@ def iterator_setstate_empty_fail(thing):
 # need to reimplement them.
 
 
+def CacheNext(item):
+    """Iterator that modifies it "next" method when iterated over."""
+    if iteration_utilities.EQ_PY2:
+        def subiter():
+            def newnext(self):
+                raise CacheNext.EXC_TYP(CacheNext.EXC_MSG)
+            Iterator.next = newnext
+            yield item
+
+        # Need to subclass a C iterator because only the "tp_iternext" slot is
+        # cached, the "__next__" method itself always behaves as expected.
+        class Iterator(filter):
+            pass
+    else:
+        def subiter():
+            def newnext(self):
+                raise CacheNext.EXC_TYP(CacheNext.EXC_MSG)
+            Iterator.__next__ = newnext
+            yield item
+
+        # Need to subclass a C iterator because only the "tp_iternext" slot is
+        # cached, the "__next__" method itself always behaves as expected.
+        class Iterator(filter):
+            pass
+
+    return Iterator(iteration_utilities.return_True, subiter())
+
+
+CacheNext.EXC_MSG = 'next call failed, because it was modified'
+CacheNext.EXC_TYP = ValueError
+
+
 class FailIter(object):
     """A class that fails when "iter" is called on it.
 
diff --git a/tests/test_alldistinct.py b/tests/test_alldistinct.py
index 97e0a02..ef0e59d 100644
--- a/tests/test_alldistinct.py
+++ b/tests/test_alldistinct.py
@@ -89,3 +89,11 @@ def test_alldistinct_failure4():
     with pytest.raises(ValueError) as exc:
         all_distinct([T(1), NoHash()])
     assert 'bad class' in str(exc)
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_alldistinct_failure5():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        all_distinct(_hf.CacheNext(1))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_allequal.py b/tests/test_allequal.py
index 78a14a9..b5d25a9 100644
--- a/tests/test_allequal.py
+++ b/tests/test_allequal.py
@@ -59,3 +59,11 @@ def test_all_equal_failure3():
     with pytest.raises(_hf.FailNext.EXC_TYP) as exc:
         all_equal(_hf.FailNext())
     assert _hf.FailNext.EXC_MSG in str(exc)
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_all_equal_failure4():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        all_equal(_hf.CacheNext(1))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_allisinstance.py b/tests/test_allisinstance.py
index 48c285b..666fe01 100644
--- a/tests/test_allisinstance.py
+++ b/tests/test_allisinstance.py
@@ -67,3 +67,11 @@ def test_allisinstance_failure4():
     with pytest.raises(_hf.FailingIsinstanceClass.EXC_TYP) as exc:
         all_isinstance(toT([1, 2, 3]), _hf.FailingIsinstanceClass)
     assert _hf.FailingIsinstanceClass.EXC_MSG in str(exc)
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_allisinstance_failure5():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        all_isinstance(_hf.CacheNext(1), int)
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_allmonotone.py b/tests/test_allmonotone.py
index 728e994..957fe9f 100644
--- a/tests/test_allmonotone.py
+++ b/tests/test_allmonotone.py
@@ -96,3 +96,11 @@ def test_all_monotone_failure4():
     # too few arguments
     with pytest.raises(TypeError):
         all_monotone()
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_all_monotone_failure5():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        all_monotone(_hf.CacheNext(1))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_anyisinstance.py b/tests/test_anyisinstance.py
index 4eefea1..16ad274 100644
--- a/tests/test_anyisinstance.py
+++ b/tests/test_anyisinstance.py
@@ -72,3 +72,11 @@ def test_anyisinstance_failure4():
     with pytest.raises(_hf.FailingIsinstanceClass.EXC_TYP) as exc:
         any_isinstance(toT([1, 2, 3]), _hf.FailingIsinstanceClass)
     assert _hf.FailingIsinstanceClass.EXC_MSG in str(exc)
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_anyisinstance_failure5():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        any_isinstance(_hf.CacheNext(1), float)
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_argminmax.py b/tests/test_argminmax.py
index 0099c36..49d24cb 100644
--- a/tests/test_argminmax.py
+++ b/tests/test_argminmax.py
@@ -132,3 +132,11 @@ def test_argmin_failure10():
     with pytest.raises(_hf.FailIter.EXC_TYP) as exc:
         argmin(_hf.FailIter())
     assert _hf.FailIter.EXC_MSG in str(exc)
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_argmin_failure11():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        argmin(_hf.CacheNext(1))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_clamp.py b/tests/test_clamp.py
index 6e64dd3..6e5cc07 100644
--- a/tests/test_clamp.py
+++ b/tests/test_clamp.py
@@ -128,6 +128,15 @@ def test_clamp_failure5():
         clamp()
 
 
+@memory_leak_decorator(collect=True, offset=1)
+def test_clamp_failure6():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        # needs to be outside of the range and "remove=True"
+        list(clamp(_hf.CacheNext(1), 2, remove=True))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
+
+
 @memory_leak_decorator(collect=True)
 def test_clamp_copy1():
     _hf.iterator_copy(clamp([T(20), T(50)], T(10), T(100)))
diff --git a/tests/test_count.py b/tests/test_count.py
index 1942827..fef318c 100644
--- a/tests/test_count.py
+++ b/tests/test_count.py
@@ -115,3 +115,11 @@ def test_count_failure7():
     with pytest.raises(ValueError) as exc:
         count_items([T(0)], lambda x: NoBool())
     assert 'bad class' in str(exc)
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_count_failure8():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        count_items(_hf.CacheNext(1))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_dotproduct.py b/tests/test_dotproduct.py
index 8da6223..b2ad96b 100644
--- a/tests/test_dotproduct.py
+++ b/tests/test_dotproduct.py
@@ -96,3 +96,11 @@ def test_dotproduct_failure8():
     # Too few arguments
     with pytest.raises(TypeError):
         dotproduct()
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_dotproduct_failure9():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        dotproduct(_hf.CacheNext(1), _hf.CacheNext(1))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_duplicates.py b/tests/test_duplicates.py
index b48db03..cea9b6c 100644
--- a/tests/test_duplicates.py
+++ b/tests/test_duplicates.py
@@ -120,11 +120,6 @@ def test_duplicates_failure5():
     assert 'bad class' in str(exc)
 
 
-@memory_leak_decorator(collect=True)
-def test_duplicates_copy1():
-    _hf.iterator_copy(duplicates(toT([1, 1])))
-
-
 @memory_leak_decorator(collect=True)
 def test_duplicates_failure6():
     # Failure (no TypeError) when trying to hash the value
@@ -137,6 +132,14 @@ def test_duplicates_failure6():
     assert 'bad class' in str(exc)
 
 
+@memory_leak_decorator(collect=True, offset=1)
+def test_duplicates_failure7():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        list(duplicates(_hf.CacheNext(1)))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
+
+
 @memory_leak_decorator(collect=True)
 def test_duplicates_failure_setstate1():
     # __setstate__ only accepts Seen instances
@@ -155,6 +158,11 @@ def test_duplicates_failure_setstate3():
     _hf.iterator_setstate_empty_fail(duplicates(toT([1, 1])))
 
 
+@memory_leak_decorator(collect=True)
+def test_duplicates_copy1():
+    _hf.iterator_copy(duplicates(toT([1, 1])))
+
+
 @pytest.mark.xfail(iteration_utilities.EQ_PY2,
                    reason='pickle does not work on Python 2')
 @memory_leak_decorator(offset=1)
diff --git a/tests/test_groupedby.py b/tests/test_groupedby.py
index 4789913..254b719 100644
--- a/tests/test_groupedby.py
+++ b/tests/test_groupedby.py
@@ -150,3 +150,11 @@ def test_groupedby_failure9():
     # too few arguments
     with pytest.raises(TypeError):
         groupedby()
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_groupedby_failure10():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        groupedby(_hf.CacheNext(1), iteration_utilities.return_True)
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_grouper.py b/tests/test_grouper.py
index 66156ab..df45523 100644
--- a/tests/test_grouper.py
+++ b/tests/test_grouper.py
@@ -207,6 +207,16 @@ def test_grouper_failure6():
         grouper(toT([1, 2, 3, 4]))
 
 
+@memory_leak_decorator(collect=True, offset=1)
+def test_grouper_failure7():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        # I use "next" here otherwise it would be interpreted as last group...
+        # because the original "next" indicates the end of the iterator.
+        next(grouper(_hf.CacheNext(1), 2))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
+
+
 @memory_leak_decorator(collect=True)
 def test_grouper_copy1():
     _hf.iterator_copy(grouper(toT(range(10)), 3))
diff --git a/tests/test_minmax.py b/tests/test_minmax.py
index 1d7d80a..45f50ff 100644
--- a/tests/test_minmax.py
+++ b/tests/test_minmax.py
@@ -288,3 +288,11 @@ def test_minmax_failure14():
     with pytest.raises(ValueError) as exc:
         minmax(ltbutnogt(10), ltbutnogt(5))
     assert 'no gt!' in str(exc)
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_minmax_failure15():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        minmax(_hf.CacheNext(1))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_nth.py b/tests/test_nth.py
index bf44238..c25f78e 100644
--- a/tests/test_nth.py
+++ b/tests/test_nth.py
@@ -275,6 +275,14 @@ def test_nth_failures14():
     assert 'bad class' in str(exc)
 
 
+@memory_leak_decorator(collect=True, offset=1)
+def test_nth_failure15():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        nth(2)(_hf.CacheNext(1))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
+
+
 @memory_leak_decorator(offset=1)
 def test_nth_pickle1():
     x = pickle.dumps(nth(2))
diff --git a/tests/test_one.py b/tests/test_one.py
index 6547134..7a2047e 100644
--- a/tests/test_one.py
+++ b/tests/test_one.py
@@ -81,3 +81,11 @@ def test_one_failure6():
     # generator without items
     with pytest.raises(ValueError):
         one(i for i in [])
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_one_failure7():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        one(_hf.CacheNext(1))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_partition.py b/tests/test_partition.py
index 07016fe..b272a0f 100644
--- a/tests/test_partition.py
+++ b/tests/test_partition.py
@@ -118,3 +118,11 @@ def test_partition_failure7():
     with pytest.raises(ValueError) as exc:
         partition([NoBool(10)])
     assert 'bad class' in str(exc)
+
+
+@memory_leak_decorator(collect=True, offset=1)
+def test_partition_failure8():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        partition(_hf.CacheNext(1))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
diff --git a/tests/test_split.py b/tests/test_split.py
index 2291994..099497a 100644
--- a/tests/test_split.py
+++ b/tests/test_split.py
@@ -164,7 +164,7 @@ def test_split_failure6():
 
 
 @memory_leak_decorator(collect=True)
-def test_split_failure11():
+def test_split_failure7():
     # more than one keep* parameter
     with pytest.raises(ValueError) as exc:
         split(toT([1, 2, 3, 4]), T(2), eq=True,
@@ -173,7 +173,7 @@ def test_split_failure11():
 
 
 @memory_leak_decorator(collect=True)
-def test_split_failure7():
+def test_split_failure8():
     # Test that a failing iterator doesn't raise a SystemError
     with pytest.raises(_hf.FailNext.EXC_TYP) as exc:
         next(split(_hf.FailNext(), iteration_utilities.return_False))
@@ -181,7 +181,7 @@ def test_split_failure7():
 
 
 @memory_leak_decorator(collect=True)
-def test_split_failure8():
+def test_split_failure9():
     # Test that a failing iterator doesn't raise a SystemError
     with pytest.raises(_hf.FailNext.EXC_TYP) as exc:
         next(split(_hf.FailNext(offset=1),
@@ -190,20 +190,28 @@ def test_split_failure8():
 
 
 @memory_leak_decorator(collect=True)
-def test_split_failure9():
+def test_split_failure10():
     # Too few arguments
     with pytest.raises(TypeError):
         split()
 
 
 @memory_leak_decorator(collect=True)
-def test_split_failure10():
+def test_split_failure11():
     # maxsplit <= -2
     with pytest.raises(ValueError) as exc:
         split(toT([1, 2, 3, 4]), T(2), eq=True, maxsplit=-2)
     assert '`maxsplit`' in str(exc)
 
 
+@memory_leak_decorator(collect=True, offset=1)
+def test_split_failure12():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        list(split(_hf.CacheNext(1), lambda x: x == 10))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
+
+
 @memory_leak_decorator(collect=True)
 def test_split_copy1():
     _hf.iterator_copy(split(toT(range(1, 9)), equalsthreeT))
diff --git a/tests/test_starfilter.py b/tests/test_starfilter.py
index 56de09f..0ba342e 100644
--- a/tests/test_starfilter.py
+++ b/tests/test_starfilter.py
@@ -134,6 +134,16 @@ def test_starfilter_failure9():
         starfilter()
 
 
+@memory_leak_decorator(collect=True, offset=1)
+def test_starfilter_failure10():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        # won't work with return_True because then "iternext" is refreshed
+        # before the failure comes.
+        list(starfilter(iteration_utilities.return_False, _hf.CacheNext([1])))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
+
+
 @memory_leak_decorator(collect=True)
 def test_starfilter_copy1():
     _hf.iterator_copy(starfilter(operator.eq, [(T(1), T(1)), (T(2), T(2))]))
diff --git a/tests/test_successive.py b/tests/test_successive.py
index 7c600f9..51b8e3b 100644
--- a/tests/test_successive.py
+++ b/tests/test_successive.py
@@ -93,6 +93,14 @@ def test_successive_failure4():
         successive()
 
 
+@memory_leak_decorator(collect=True, offset=1)
+def test_successive_failure5():
+    # Changing next method
+    with pytest.raises(_hf.CacheNext.EXC_TYP) as exc:
+        list(successive(_hf.CacheNext(1), 3))
+    assert _hf.CacheNext.EXC_MSG in str(exc)
+
+
 @memory_leak_decorator(collect=True)
 def test_successive_copy1():
     _hf.iterator_copy(successive(toT([1, 2, 3, 4])))
EOF_114329324912

python setup.py build_ext --inplace --force || fail 'Project build failed'
set +x
printf '%s\n' '>>>>> Start Test Output'
python -c 'import _pytest._code, pytest, sys; sys.exit(pytest.main(sys.argv[1:]))' -v --color=no \
    tests/test_alldistinct.py::test_alldistinct_empty1 \
    tests/test_alldistinct.py::test_alldistinct_normal1 \
    tests/test_alldistinct.py::test_alldistinct_normal2 \
    tests/test_allisinstance.py::test_allisinstance_failure5 \
    tests/test_anyisinstance.py::test_anyisinstance_failure5 \
    tests/test_groupedby.py::test_groupedby_failure10 \
    tests/test_grouper.py::test_grouper_failure7 \
    tests/test_nth.py::test_nth_failure15 \
    tests/test_partition.py::test_partition_failure8 \
    tests/test_starfilter.py::test_starfilter_failure10 2>&1 | sed -E 's/ <- [^ ]+ (PASSED|FAILED|ERROR|SKIPPED)/ \1/'
test_status=$?
# SWE-bench records the status of the command immediately before the end marker.
(exit "$test_status")
printf '%s\n' '>>>>> End Test Output'
git checkout 5e2f2df0ba543352ae28d7b4c23d0be1008aebf6 -- tests/helper_funcs.py tests/test_alldistinct.py tests/test_allequal.py tests/test_allisinstance.py tests/test_allmonotone.py tests/test_anyisinstance.py tests/test_argminmax.py tests/test_clamp.py tests/test_count.py tests/test_dotproduct.py tests/test_duplicates.py tests/test_groupedby.py tests/test_grouper.py tests/test_minmax.py tests/test_nth.py tests/test_one.py tests/test_partition.py tests/test_split.py tests/test_starfilter.py tests/test_successive.py || fail 'Test file restoration failed'
exit "$test_status"
