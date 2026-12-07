#!/bin/bash
set -uo pipefail
ulimit -c 0

fail() {
    printf '%s\n' '>>>>> Tests Errored' "$1" >&2
    exit 2
}

cd /testbed || fail 'Cannot enter /testbed'
[[ "$(git rev-parse HEAD)" == "f7ed3ffcb94991dc7e6fcee40d19c5247f07f642" ]] || fail 'Unexpected Base commit'
git checkout f7ed3ffcb94991dc7e6fcee40d19c5247f07f642 -- src/test/python/jpy_typeres_test.py || fail 'Test file restoration failed'
git apply --whitespace=nowarn - <<'EOF_114329324912' || fail 'Test patch application failed'
diff --git a/src/test/python/jpy_typeres_test.py b/src/test/python/jpy_typeres_test.py
index 3db1aa2..f05f698 100644
--- a/src/test/python/jpy_typeres_test.py
+++ b/src/test/python/jpy_typeres_test.py
@@ -39,6 +39,14 @@ class TestTypeResolution(unittest.TestCase):
         value = thing.getValue()
         self.assertEqual(value, 2011)
 
+    # see https://github.com/bcdev/jpy/issues/64
+    def test_ThatInterfaceTypesIncludeMethodsOfExtendedTypes(self):
+        ObjectInput = jpy.get_type('java.io.ObjectInput', resolve=True)
+        # assert that a method declared of java.io.ObjectInput is in __dict__
+        self.assertTrue('readObject' in ObjectInput.__dict__)
+        # assert that a method declared of java.io.DataInput is in __dict__
+        self.assertTrue('readLine' in ObjectInput.__dict__)
+
 
 if __name__ == '__main__':
     print('\nRunning ' + __file__)
EOF_114329324912

(python3 setup.py clean build_ext --inplace --force && mvn -o -B clean test-compile) || fail 'Project build failed'
set +x
printf '%s\n' '>>>>> Start Test Output'
python3 /opt/clb/run_unittest.py \
    src/test/python/jpy_typeres_test.py::TestTypeResolution::test_ThatTypeIsResolvedLate \
    src/test/python/jpy_typeres_test.py::TestTypeResolution::test_ThatInterfaceTypesIncludeMethodsOfExtendedTypes
test_status=$?
# SWE-bench records the status of the command immediately before the end marker.
(exit "$test_status")
printf '%s\n' '>>>>> End Test Output'
git checkout f7ed3ffcb94991dc7e6fcee40d19c5247f07f642 -- src/test/python/jpy_typeres_test.py || fail 'Test file restoration failed'
exit "$test_status"
