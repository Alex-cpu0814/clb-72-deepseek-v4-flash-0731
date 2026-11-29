#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff d14567567ac1281e978790b9170c981113de282f
git checkout d14567567ac1281e978790b9170c981113de282f -- tests/runtests.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/src/jep/test/TestCompiledScript.java b/src/jep/test/TestCompiledScript.java
new file mode 100644
index 0000000..6f297f8
--- /dev/null
+++ b/src/jep/test/TestCompiledScript.java
@@ -0,0 +1,34 @@
+package jep.test;
+
+import java.lang.IllegalStateException;
+import java.lang.Boolean;
+
+import jep.Jep;
+import jep.JepConfig;
+import jep.JepException;
+
+/**
+ * Tests that a compiled script can be loaded by Jep.runscript()
+ * 
+ * Created: May 2017
+ * 
+ * @author Ben Steffensmeier
+ */
+public class TestCompiledScript {
+
+    public static void main(String[] args) throws JepException{
+        JepConfig config = new JepConfig();
+        config.addIncludePaths(".");
+        Jep jep = new Jep(config);
+        jep.eval("import py_compile");
+        jep.eval("py_compile.compile(file='build/testScript.py', cfile='build/testScript.pyc')");
+        jep.eval(null);
+        jep.runScript("build/testScript.pyc");
+        Object result = jep.getValue("isGood()");
+        jep.close();
+        if(!Boolean.TRUE.equals(result)){
+            throw new IllegalStateException("isGood() returned " + result);
+        }
+    }
+
+}
diff --git a/tests/test_run_script.py b/tests/test_run_script.py
new file mode 100644
index 0000000..d406d60
--- /dev/null
+++ b/tests/test_run_script.py
@@ -0,0 +1,26 @@
+import unittest
+import os
+import os.path
+
+from tests.jep_pipe import jep_pipe
+from tests.jep_pipe import build_java_process_cmd
+
+
+class TestRunScript(unittest.TestCase):
+
+    def setUp(self):
+        with open('build/testScript.py', 'w') as testScript:
+            testScript.write("def isGood():\n")
+            testScript.write("    return True\n")
+        
+
+    def test_compiledScript(self):
+        jep_pipe(build_java_process_cmd('jep.test.TestCompiledScript'))
+
+
+    def tearDown(self):
+        if os.path.exists('build/testScript.py'):
+            os.remove('build/testScript.py')
+        if os.path.exists('build/testScript.pyc'):
+            os.remove('build/testScript.pyc')
+
EOF_114329324912
sed -i 's/unittest.TextTestRunner()/unittest.TextTestRunner(verbosity=2)/' tests/runtests.py || exit 2
: '>>>>> Start Test Output'
(python setup.py test 2>&1) | cat
: '>>>>> End Test Output'
git checkout d14567567ac1281e978790b9170c981113de282f -- tests/runtests.py
rm -f -- src/jep/test/TestCompiledScript.java tests/test_run_script.py
