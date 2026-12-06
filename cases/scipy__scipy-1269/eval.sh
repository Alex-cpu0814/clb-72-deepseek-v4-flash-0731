#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff bf05e8d3412e2d96ab6735b6935e2a65f2620c30
git checkout bf05e8d3412e2d96ab6735b6935e2a65f2620c30 -- scipy/ndimage/tests/test_regression.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/scipy/ndimage/tests/test_regression.py b/scipy/ndimage/tests/test_regression.py
index a824679..28d7553 100644
--- a/scipy/ndimage/tests/test_regression.py
+++ b/scipy/ndimage/tests/test_regression.py
@@ -16,5 +16,19 @@ def test_zoom_output_shape():
     x = np.arange(12).reshape((3,4))
     ndimage.zoom(x, 2, output=np.zeros((6,8)))
 
+def test_ticket_742():
+    def SE(img, thresh=.7, size=4):
+        mask = img > thresh
+        rank = len(mask.shape)
+        la, co = ndimage.label(mask,
+                               ndimage.generate_binary_structure(rank, rank))
+        slices = ndimage.find_objects(la)
+
+    if np.dtype(np.intp) != np.dtype('i'):
+        shape=(3,1240,1240)
+        a = np.random.rand(np.product(shape)).reshape(shape)
+        # shouldn't crash
+        SE(a)
+
 if __name__ == "__main__":
     run_module_suite()
EOF_114329324912
(python setup.py build_ext --inplace -j 4 &&
    sed -i '/from numpy\._import_tools import PackageLoader/,/pkgload(verbose=SCIPY_IMPORT_VERBOSE,postpone=True)/d' build/py3k/scipy/__init__.py) || exit 2
: '>>>>> Start Test Output'
(cd build/py3k && python -m pytest --forked -vv --color=no -o console_output_style=classic \
    scipy/ndimage/tests/test_regression.py::test_byte_order_median \
    scipy/ndimage/tests/test_regression.py::test_zoom_output_shape \
    scipy/ndimage/tests/test_regression.py::test_ticket_742) | cat
: '>>>>> End Test Output'
git checkout bf05e8d3412e2d96ab6735b6935e2a65f2620c30 -- scipy/ndimage/tests/test_regression.py
