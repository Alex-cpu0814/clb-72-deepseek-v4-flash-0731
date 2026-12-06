#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 9eeb14c4c8b2d0e49feece90a6e330826b49c7dd
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/tests/test_pyembed_version.py b/tests/test_pyembed_version.py
new file mode 100644
--- /dev/null
+++ b/tests/test_pyembed_version.py
@@ -0,0 +1,33 @@
+import glob
+import os
+import subprocess
+import sys
+import unittest
+
+
+@unittest.skipIf(sys.platform.startswith('win'), 'subprocess complications on Windows')
+class TestPyembedVersion(unittest.TestCase):
+
+    def test_pyembed_version_startup(self):
+        jars = glob.glob('build/java/jep-[0-9]*.jar')
+        natives = glob.glob('build/lib*/jep*.so')
+        self.assertEqual(len(jars), 1, jars)
+        self.assertEqual(len(natives), 1, natives)
+        command = ['java', '-ea', '-classpath', jars[0],
+                   '-Djava.library.path=' + os.path.dirname(natives[0]),
+                   'jep.Run', os.path.abspath(__file__)]
+        environment = os.environ.copy()
+        if sys.platform.startswith('linux'):
+            environment['MALLOC_CHECK_'] = '3'
+        process = subprocess.Popen(command, stdout=subprocess.PIPE,
+                                   stderr=subprocess.STDOUT, env=environment)
+        try:
+            output, _ = process.communicate(timeout=60)
+        except subprocess.TimeoutExpired:
+            process.kill()
+            output, _ = process.communicate()
+            self.fail('JEP startup timed out:\n' + output.decode('utf-8', 'replace'))
+        self.assertEqual(process.returncode, 0, output.decode('utf-8', 'replace'))
+
+
+assert sys.version
EOF_114329324912
ulimit -c 0 || exit 2
python setup.py build || exit 2
ln -sf jep.cpython-35m-x86_64-linux-gnu.so build/lib.linux-x86_64-3.5/libjep.so || exit 2
export LD_LIBRARY_PATH="/opt/anaconda3/lib:build/lib.linux-x86_64-3.5:${LD_LIBRARY_PATH:-}"
export LD_PRELOAD=/opt/anaconda3/lib/libpython3.5m.so.1.0 || exit 2
: '>>>>> Start Test Output'
(python -m unittest -v tests.test_pyembed_version 2>&1) | cat
: '>>>>> End Test Output'
rm -f -- tests/test_pyembed_version.py
