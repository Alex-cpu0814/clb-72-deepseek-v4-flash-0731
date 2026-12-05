#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 018986cb0260881827c6ef33cd2d804f54e39c85
git checkout 018986cb0260881827c6ef33cd2d804f54e39c85 -- scipy/signal/tests/test_signaltools.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/scipy/signal/tests/test_signaltools.py b/scipy/signal/tests/test_signaltools.py
index 2b5cc6a0..bd64fcff 100644
--- a/scipy/signal/tests/test_signaltools.py
+++ b/scipy/signal/tests/test_signaltools.py
@@ -1062,6 +1062,17 @@ class TestMedFilt:
         assert_equal(signal.medfilt(in_typed).dtype, dtype)
         assert_equal(signal.medfilt2d(in_typed).dtype, dtype)
 
+    @pytest.mark.parametrize('dtype', [np.bool_, np.cfloat, np.cdouble,
+                                       np.clongdouble, np.float16,])
+    def test_invalid_dtypes(self, dtype):
+        in_typed = np.array(self.IN, dtype=dtype)
+        with pytest.raises(ValueError, match="order_filterND"):
+            signal.medfilt(in_typed)
+
+        with pytest.raises(ValueError, match="order_filterND"):
+            signal.medfilt2d(in_typed)
+
+
     def test_none(self):
         # gh-1651, trac #1124. Ensure this does not segfault.
         with pytest.warns(UserWarning):
EOF_114329324912
python setup.py build_ext --inplace -j 4 || exit 2
: '>>>>> Start Test Output'
(python -m pytest --forked -vv --color=no -o console_output_style=classic \
    scipy/signal/tests/test_signaltools.py::TestMedFilt::test_basic \
    scipy/signal/tests/test_signaltools.py::TestMedFilt::test_none \
    'scipy/signal/tests/test_signaltools.py::TestMedFilt::test_invalid_dtypes[float16]') | cat
: '>>>>> End Test Output'
git checkout 018986cb0260881827c6ef33cd2d804f54e39c85 -- scipy/signal/tests/test_signaltools.py
