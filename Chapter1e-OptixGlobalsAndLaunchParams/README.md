# Step 1e: OptiX "Globals" and OWL "Launch Params"

Renders exactly the same image as 1d. The difference is that the frame
buffer is passed through per-launch **launch params** (OptiX "globals"
in constant memory) instead of raygen program data in the SBT.

## Recipe: from step 1d to this step

1. add `__constant__ OptixGlobals optixLaunchParams;`. Mention that
   this name is *required*
2. device code: the raygen stays the same, but it reads
   `optixLaunchParams` instead of its SBT program data
3. create the launch params the same way as the raygen's vars, just
   without a module and entry point
4. all `owlRayGenSet*()` calls become `owlParamsSet*()`
5. `owlRayGenLaunch2D()` becomes `owlLaunch2D(rg,w,h,lp)` (no 'Params'
   in the name). This is the preferred and recommended way to launch

## What's new relative to 1d

- **`deviceCode.h`**: the frame-buffer members move from `RayGenData`
  (now empty) into a new `struct OptixGlobals`.
- **`deviceCode.cu`**: declares
  `__constant__ OptixGlobals optixLaunchParams;`. That variable
  **must** be named `optixLaunchParams`, because OWL looks it up by
  name. The raygen program reads `optixLaunchParams.frameBuffer`
  instead of `getProgramData<>()`.
- **Host**:
  - `owlParamsCreate(owl, sizeof(OptixGlobals), lpVars, -1)` creates
    an `OWLLaunchParams`. It's declared just like a program's vars,
    but without a module or entry point, because it's only data.
  - `owlRayGenSet*()` become `owlParamsSet*()`.
  - The SBT can now be built *before* the frame buffer data is set,
    since that data no longer lives in the SBT.
  - `owlRayGenLaunch2D(rg, w, h)` becomes `owlLaunch2D(rg, w, h, lp)`.

Why bother: launch params can change every launch (and can differ
between concurrent launches) without rebuilding the SBT. All later
samples put per-frame data (frame buffer, camera, frame counters) in
the launch params.

## Result

![final image of this step](result.jpg)
