#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff eb8b4aebe42f39f7e536a603e8cd25d9cf104e22
git checkout eb8b4aebe42f39f7e536a603e8cd25d9cf104e22 -- python/tests/test_highlevel.py python/tests/test_lowlevel.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/python/tests/test_highlevel.py b/python/tests/test_highlevel.py
index e76bb98..1014aa9 100644
--- a/python/tests/test_highlevel.py
+++ b/python/tests/test_highlevel.py
@@ -1887,6 +1887,18 @@ class TestTree(HighLevelTestCase):
             for tree in ts.trees():
                 self.verify_newick(tree)
 
+    def test_newick_large_times(self):
+        for n in [2, 10, 20, 100]:
+            ts = msprime.simulate(n, Ne=100e6, random_seed=1)
+            tree = ts.first()
+            for precision in [0, 1, 16]:
+                newick_py = tree.newick(
+                    node_labels={u: str(u + 1) for u in ts.samples()},
+                    precision=precision,
+                )
+                newick_c = tree.newick(precision=precision)
+                self.assertEqual(newick_c, newick_py)
+
     def test_as_dict_of_dicts(self):
         for ts in get_example_tree_sequences():
             tree = next(ts.trees())
diff --git a/python/tests/test_lowlevel.py b/python/tests/test_lowlevel.py
index 6bbad57..1679212 100644
--- a/python/tests/test_lowlevel.py
+++ b/python/tests/test_lowlevel.py
@@ -1841,10 +1841,15 @@ class TestTree(LowLevelTestCase):
         self.assertEqual(st.get_newick(0), b"1;")
         for bad_type in [None, "", [], {}]:
             self.assertRaises(TypeError, st.get_newick, precision=bad_type)
-            self.assertRaises(TypeError, st.get_newick, ts, time_scale=bad_type)
+            self.assertRaises(TypeError, st.get_newick, ts, buffer_size=bad_type)
         while st.next():
-            newick = st.get_newick(st.get_left_root())
+            u = st.get_left_root()
+            newick = st.get_newick(u)
             self.assertTrue(newick.endswith(b";"))
+            with self.assertRaises(ValueError):
+                st.get_newick(u, buffer_size=-1)
+            with self.assertRaises(_tskit.LibraryError):
+                st.get_newick(u, buffer_size=1)
 
     def test_index(self):
         for ts in self.get_example_tree_sequences():
EOF_114329324912
(cd python && python setup.py build_ext --inplace) || exit 2
: '>>>>> Start Test Output'
(python -m pytest -c /dev/null --rootdir=/testbed -p no:cacheprovider -vv --color=no -o console_output_style=classic \
    python/tests/test_highlevel.py::TestTree::test_newick \
    python/tests/test_lowlevel.py::TestTree::test_newick_precision \
    python/tests/test_highlevel.py::TestTree::test_newick_large_times \
    python/tests/test_lowlevel.py::TestTree::test_newick_interface) | cat
: '>>>>> End Test Output'
git checkout eb8b4aebe42f39f7e536a603e8cd25d9cf104e22 -- python/tests/test_highlevel.py python/tests/test_lowlevel.py
