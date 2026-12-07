#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff b65b21c397381351965bf3f590054d2bccdd03d2
git checkout b65b21c397381351965bf3f590054d2bccdd03d2 -- numpy/core/tests/test_multiarray.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/numpy/core/tests/test_multiarray.py b/numpy/core/tests/test_multiarray.py
index 50a0205..ccfbe35 100644
--- a/numpy/core/tests/test_multiarray.py
+++ b/numpy/core/tests/test_multiarray.py
@@ -946,6 +946,26 @@ class TestSummarization(TestCase):
         assert repr(A) == reprA
 
 
+class TestChoose(TestCase):
+    def setUp(self):
+        self.x = 2*ones((3,),dtype=int)
+        self.y = 3*ones((3,),dtype=int)
+        self.x2 = 2*ones((2,3), dtype=int)
+        self.y2 = 3*ones((2,3), dtype=int)        
+        self.ind = [0,0,1]
+
+    def test_basic(self):
+        A = np.choose(self.ind, (self.x, self.y))
+        assert_equal(A, [2,2,3])
+
+    def test_broadcast1(self):
+        A = np.choose(self.ind, (self.x2, self.y2))
+        assert_equal(A, [[2,2,3],[2,2,3]])
+    
+    def test_broadcast2(self):
+        A = np.choose(self.ind, (self.x, self.y2))
+        assert_equal(A, [[2,2,3],[2,2,3]])
+        
 
 if __name__ == "__main__":
     run_module_suite()
EOF_114329324912
(sed -i '5i from distutils.errors import DistutilsExecError' numpy/distutils/ccompiler.py &&
    python2.7 setup.py build_ext -i --force &&
    git checkout b65b21c397381351965bf3f590054d2bccdd03d2 -- numpy/distutils/ccompiler.py) || exit 2
: '>>>>> Start Test Output'
(python2.7 -m nose -v \
    numpy/core/tests/test_multiarray.py:TestChoose.test_basic \
    numpy/core/tests/test_multiarray.py:TestChoose.test_broadcast1 \
    numpy/core/tests/test_multiarray.py:TestChoose.test_broadcast2 2>&1) | cat
: '>>>>> End Test Output'
git checkout b65b21c397381351965bf3f590054d2bccdd03d2 -- numpy/core/tests/test_multiarray.py
