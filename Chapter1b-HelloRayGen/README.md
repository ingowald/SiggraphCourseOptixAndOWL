# Step 1b: Hello RayGen

Builds the first actual OptiX pipeline: a single **raygen** program
that prints "Hello OWL (from device!)" from launch index (0,0).

## Recipe: from step 1a to this step

1. add `CUDA` to the languages in `project()`
2. use `embed_ptx()` to compile `deviceCode.cu` and embed the PTX.
   Explain the naming: `deviceCode.cu` becomes `deviceCode_ptx[]`
3. create a module from the embedded PTX
4. create the raygen program
5. build the programs, the pipeline, *and* the SBT (the raygen is in
   the SBT, too)
6. launch the raygen

## What's new relative to 1a

- **Device code** (`deviceCode.cu`, new): a raygen program declared
  with `OPTIX_RAYGEN_PROGRAM(helloOWL)()`. It uses
  `optixGetLaunchIndex()` and device-side `printf`.
- **CMake**:
  - the project now enables the `CUDA` language
    (`project(... LANGUAGES CXX CUDA)`)
  - `embed_ptx()` precompiles `deviceCode.cu` to PTX and embeds it in
    the executable. The embedded string is named after the source
    file: `deviceCode.cu` becomes `extern "C" char deviceCode_ptx[]`.
    The app links against the generated `c1b_embedded_deviceCode`
    target.
- **Host code**, the canonical OWL setup sequence:
  1. `owlModuleCreate(owl, deviceCode_ptx)`: create a module from the
     embedded PTX
  2. `owlRayGenCreate(owl, mod, "helloOWL", 0, nullptr, 0)`: a raygen
     program object (no program data yet)
  3. `owlBuildPrograms()`, `owlBuildPipeline()`, `owlBuildSBT()`. Even
     with no geometry, the raygen record lives in the SBT, so the SBT
     has to be built.
  4. `owlRayGenLaunch2D(rg, 100, 100)`: launch
  5. release the raygen and module, then destroy the context

## Result

No image; the sample's console output looks like this:

```
Getting ready for our first launch:
- creating OWL context...
- creating module from precompiled device code...
- creating raygen program object...
- building actual device programs...
- building RTX pipeline...
- building SBT (no geoms, but raygen is part of SBT, too!)...
- launching raygen...
********************************************
Hello OWL (from device!)
********************************************
Launch completed. Sample done; cleaning up:
- releasing raygen...
- releasing module...
- destroying OWL context...
All good! - Sample concluded successfully...
```
