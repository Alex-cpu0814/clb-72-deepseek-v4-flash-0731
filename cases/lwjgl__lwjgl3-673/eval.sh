#!/bin/bash
set -uxo pipefail
cd /testbed
git config --global --add safe.directory /testbed
git status
git show --no-patch --oneline HEAD
git -c core.fileMode=false diff 307ebed6ef6ba420b2165ddb2ec21dd9a37479df
git checkout 307ebed6ef6ba420b2165ddb2ec21dd9a37479df -- modules/lwjgl/vulkan/src/test/java/org/lwjgl/vulkan/VulkanTest.java || exit 2
git apply -v - <<'EOF_114329324912' || exit 2
diff --git a/modules/lwjgl/vulkan/src/test/java/org/lwjgl/vulkan/VkFramebufferCreateInfoTest.java b/modules/lwjgl/vulkan/src/test/java/org/lwjgl/vulkan/VkFramebufferCreateInfoTest.java
new file mode 100644
index 0000000..7a8a5dc
--- /dev/null
+++ b/modules/lwjgl/vulkan/src/test/java/org/lwjgl/vulkan/VkFramebufferCreateInfoTest.java
@@ -0,0 +1,68 @@
+/*
+ * Copyright LWJGL. All rights reserved.
+ * License terms: https://www.lwjgl.org/license
+ */
+package org.lwjgl.vulkan;
+
+import org.lwjgl.system.MemoryStack;
+import org.testng.annotations.Test;
+
+import java.lang.reflect.InvocationTargetException;
+import java.lang.reflect.Method;
+
+import static org.lwjgl.system.MemoryStack.stackPush;
+import static org.testng.Assert.assertEquals;
+import static org.testng.Assert.assertNull;
+
+public class VkFramebufferCreateInfoTest {
+
+    @Test
+    public void testNullAttachmentsPreserveAttachmentCount() {
+        try (MemoryStack stack = stackPush()) {
+            VkFramebufferCreateInfo info =
+                VkFramebufferCreateInfo.callocStack(stack);
+
+            info.flags(VK12.VK_FRAMEBUFFER_CREATE_IMAGELESS_BIT);
+
+            VkFramebufferCreateInfo.nattachmentCount(info.address(), 2);
+            info.pAttachments(null);
+
+            assertEquals(
+                info.attachmentCount(),
+                2,
+                "Setting pAttachments to NULL must not clear attachmentCount"
+            );
+            assertNull(
+                info.pAttachments(),
+                "pAttachments must remain NULL for an imageless framebuffer"
+            );
+        }
+    }
+
+    @Test
+    public void testNullAttachmentsPassGeneratedValidation() throws Throwable {
+        try (MemoryStack stack = stackPush()) {
+            VkFramebufferCreateInfo info =
+                VkFramebufferCreateInfo.callocStack(stack);
+
+            info.flags(VK12.VK_FRAMEBUFFER_CREATE_IMAGELESS_BIT);
+            info.pAttachments(null);
+
+            VkFramebufferCreateInfo.nattachmentCount(info.address(), 2);
+
+            try {
+                Method validate =
+                    VkFramebufferCreateInfo.class.getMethod(
+                        "validate",
+                        long.class
+                    );
+
+                validate.invoke(null, info.address());
+            } catch (NoSuchMethodException ignored) {
+                // A fixed generated binding may omit this validator.
+            } catch (InvocationTargetException e) {
+                throw e.getCause();
+            }
+        }
+    }
+}
EOF_114329324912
: '>>>>> Start Test Output'
(
    rm -f -- bin/test/testng-results.xml || exit 2
    ant_status=0
    ant -noinput -propertyfile /opt/clb/lwjgl-vulkan.properties all || ant_status=$?
    bash /opt/clb/format-testng-results.sh bin/test/testng-results.xml /opt/clb/lwjgl-config/tests.xml || exit 2
    exit "$ant_status"
) | cat
: '>>>>> End Test Output'
git checkout 307ebed6ef6ba420b2165ddb2ec21dd9a37479df -- modules/lwjgl/vulkan/src/test/java/org/lwjgl/vulkan/VulkanTest.java
rm -f -- modules/lwjgl/vulkan/src/test/java/org/lwjgl/vulkan/VkFramebufferCreateInfoTest.java
