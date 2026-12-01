# UNIT A — FluidAudio 0.15.6 manifest/API refresh

Status: **BLOCKED by filesystem sandbox**.

The assigned repository `/Users/rodrigoarista/Downloads/vozctl` is readable but is outside this agent's writable roots. An `apply_patch` targeting `Package.swift` was rejected with `writing outside of the project`, and creating `.artifacts/agent-reports/unit-manifest.md` there failed with `Operation not permitted`.

## Intended minimal change

```diff
-// swift-tools-version: 5.10
+// swift-tools-version: 6.0
-    platforms: [.macOS("14.0")],
+    platforms: [.macOS(.v15)],
-        .package(url: "https://github.com/FluidInference/FluidAudio.git", exact: "0.12.4")
+        .package(url: "https://github.com/FluidInference/FluidAudio.git", from: "0.15.6")
```

REUSE: existing SwiftPM executable target and `FluidAudio` product dependency.
ADAPT: tools version, deployment target, and dependency requirement only.
REJECT: new dependencies or target changes.

## Verification

Not run. `swift package resolve` and `swift build` necessarily write `Package.resolved` and `.build`, which the sandbox disallows in the assigned repository. The existing checkout and lockfile remain at FluidAudio 0.12.4; consequently, no honest 0.15.6 source line anchors can be reported from local evidence.

Required rerun after granting write access:

```sh
SWIFTPM_CUSTOM_LIBS_DIR=$HOME/.swiftpm-manifestapi swift package resolve
SWIFTPM_CUSTOM_LIBS_DIR=$HOME/.swiftpm-manifestapi swift build
```
