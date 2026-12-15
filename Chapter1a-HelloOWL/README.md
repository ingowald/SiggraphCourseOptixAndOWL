# Step 1a: Hello OWL

The minimal "is my system set up correctly?" sample. It creates an OWL
context on GPU 0, prints a message, destroys the context again, and
exits. It does not compile any device code and does not launch
anything.

If this sample doesn't build or run, something is wrong with the host
setup: CMake, the C++ compiler, the CUDA toolkit, the GPU, or the
driver (OptiX itself ships with the driver; its headers come with
OWL).

## What this step shows

- **CMake**: how to pull OWL into a project
  (`add_subdirectory(../submodules/owl ...)`, guarded by
  `if (NOT(TARGET owl::owl))` so the sample also builds standalone),
  and how to link against `owl::owl_static`.
- **Context lifetime**: `owlContextCreate(&gpuID,1)` to create a
  context on a specific GPU, and `owlContextDestroy()` to release it
  (and everything created through it).

## Files

- `hostCode.cpp`: the entire sample
- `CMakeLists.txt`: builds `c1a-HelloOWL`

## Result

No image; the sample's console output looks like this:

```
**********************************************************************
Chapter1a_HelloOWL
**********************************************************************
This sample won't do anything useful (nor produce any outputs beyond
these messages); it primarily exists to allow for checking whether the
host system contains everything to build and run an OptiX/OWL program
So: Here we go - trying to create an OWL context. If this fails,
please make sure to check that you actually have a OptiX-capable
driver running.
Hello OWL!!!
OWL Context is now active, and we could now use this to create
geometries, build BVHes, etc...  We'll do this in a later sample, for
now this will just shut down again...
All good! - if you see this message we could properly create and take
down a OWL context... your system is ready for use with OptiX and OWL!
```
