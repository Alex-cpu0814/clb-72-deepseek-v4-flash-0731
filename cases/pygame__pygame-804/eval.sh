#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 8a63c06f2e082b8c7e3c0fce035a0a7e4ca55d85
git checkout 8a63c06f2e082b8c7e3c0fce035a0a7e4ca55d85 -- test/event_test.py || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/test/event_test.py b/test/event_test.py
index de9cb1a34..8db99a99c 100644
--- a/test/event_test.py
+++ b/test/event_test.py
@@ -147,6 +147,13 @@ class EventModuleTest(unittest.TestCase):
         self.assertEqual(len(queue), event_cnt)
         self.assertTrue(all(e.type == pygame.USEREVENT for e in queue))
 
+    def test_get_type(self):
+        ev = pygame.event.Event(pygame.USEREVENT)
+        pygame.event.post(ev)
+        queue = pygame.event.get(pygame.USEREVENT)
+        self.assertEqual(len(queue), 1)
+        self.assertEqual(queue[0].type, pygame.USEREVENT)
+
     def test_clear(self):
         """Ensure clear() removes all the events on the queue."""
         for e in events:
@@ -188,6 +195,10 @@ class EventModuleTest(unittest.TestCase):
 
         self.assertTrue(pygame.event.peek(event_types))
 
+    def test_peek_empty(self):
+        pygame.event.clear()
+        self.assertFalse(pygame.event.peek())
+
     def test_set_allowed(self):
         """Ensure a blocked event type can be unblocked/allowed."""
         event = events[0]
EOF_114329324912
(python setup.py build --build-lib /testbed/build/local --build-temp /testbed/build/temp --force &&
    cp src_py/freesansbold.ttf /testbed/build/local/pygame/freesansbold.ttf) || exit 2
: '>>>>> Start Test Output'
(xvfb-run -a python -c 'import unittest; unittest.main(module=None, testRunner=unittest.TextTestRunner(verbosity=2, descriptions=False))' \
    test.event_test.EventModuleTest.test_get \
    test.event_test.EventModuleTest.test_peek \
    test.event_test.EventModuleTest.test_get_type \
    test.event_test.EventModuleTest.test_peek_empty 2>&1) | cat
: '>>>>> End Test Output'
git checkout 8a63c06f2e082b8c7e3c0fce035a0a7e4ca55d85 -- test/event_test.py
