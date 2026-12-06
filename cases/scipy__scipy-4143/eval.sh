#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff fc6b387bc0c51b5b252712584580b4f0975498fb
git checkout fc6b387bc0c51b5b252712584580b4f0975498fb -- scipy/ndimage/tests/test_ndimage.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/scipy/ndimage/tests/test_ndimage.py b/scipy/ndimage/tests/test_ndimage.py
index bfe9161d..9c505ae7 100644
--- a/scipy/ndimage/tests/test_ndimage.py
+++ b/scipy/ndimage/tests/test_ndimage.py
@@ -32,11 +32,12 @@ from __future__ import division, print_function, absolute_import
 
 import warnings
 import math
+import sys
 
 import numpy
 from numpy import fft
 from numpy.testing import (assert_, assert_equal, assert_array_equal,
-        run_module_suite, assert_array_almost_equal, assert_almost_equal)
+        run_module_suite, assert_array_almost_equal, assert_almost_equal, dec)
 import scipy.ndimage as ndimage
 
 
@@ -1705,6 +1706,16 @@ class TestNdimage:
         assert_array_almost_equal(out, [[0, 0], [0, 4], [0, 7]])
         assert_array_almost_equal(out, ndimage.shift(data[:,::2], (1, 1)))
 
+    # do not run on 32 bit or windows (no sparse memory)
+    @dec.skipif('win32' in sys.platform or numpy.intp(0).itemsize < 8)
+    def test_map_coordinates_large_data(self):
+        # check crash on large data
+        n = 30000
+        a = numpy.empty(n**2, dtype=numpy.float32).reshape(n, n)
+        # fill the part we might read
+        a[n - 3:,n - 3:] = 0
+        ndimage.map_coordinates(a, [[n - 1.5], [n - 1.5]], order=1)
+
     def test_affine_transform01(self):
         data = numpy.array([1])
         for order in range(0, 6):
EOF_114329324912
python setup.py build_ext --inplace -j 4 || exit 2
: '>>>>> Start Test Output'
(python -m pytest --forked -vv --color=no -o console_output_style=classic \
    scipy/ndimage/tests/test_ndimage.py::TestNdimage::test_map_coordinates01 \
    scipy/ndimage/tests/test_ndimage.py::TestNdimage::test_map_coordinates02 \
    scipy/ndimage/tests/test_ndimage.py::TestNdimage::test_map_coordinates_large_data) | cat
: '>>>>> End Test Output'
git checkout fc6b387bc0c51b5b252712584580b4f0975498fb -- scipy/ndimage/tests/test_ndimage.py
