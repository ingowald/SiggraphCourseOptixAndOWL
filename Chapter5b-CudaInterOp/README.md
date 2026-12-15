# Step 5b: CUDA Interop

Animates the 5a sphere scene with plain **CUDA kernels** that write
directly into OWL's buffers every frame, then refits the scene by
rebuilding the accels and the SBT.

## Recipe: from step 5a to this step

1. the host code is now a `.cu` file, not `.cpp`
2. keep the OWL buffer handles for sphere positions and materials
3. add CUDA kernels that animate those every frame
4. after animating: rebuild the accels (`owlGroupBuildAccel()`) and
   the SBT (`owlBuildSBT()`)
5. reset accumulation every frame, and seed the random numbers with a
   separate, never-reset `frameID`

## What's new relative to 5a

- **`hostCode.cpp` becomes `hostCode.cu`** so the host file can
  contain (and launch) CUDA kernels. CMake picks it up as a CUDA
  source.
- **Host**:
  - generates two random material configurations per sphere, and
    uploads both with plain `cudaMalloc`/`cudaMemcpy` (freed again in
    the destructor)
  - keeps the OWL buffer and geom handles as class members, so they
    can be updated every frame
  - `animateInCUDA()`, called at the start of every `render()`:
    - gets raw device pointers with `owlBufferGetPointer(buf, 0)`
    - launches kernels that interpolate the material colors and move
      the small spheres up and down over time (positions are written
      in place)
    - `cudaDeviceSynchronize()`, then `owlGroupBuildAccel(blas)`,
      `owlGroupBuildAccel(tlas)`, and `owlBuildSBT()`, because the
      sphere positions feed into the bounds programs and BVH
- **Accumulation** is reset every frame (the scene is always moving).
  To make up for that, the raygen program traces **8 samples per
  pixel** per frame.
- **Random seed**: since `accumID` is now always 0, a separate
  `frameID` launch parameter (a running frame counter that never gets
  reset) seeds the random number generator. Seeding with `accumID`
  would reuse the same random numbers every frame, giving a static
  noise pattern that doesn't move with the animated scene.

## Result

![final image of this step](result.jpg)

(One frame of the animation, at 8 samples per pixel.)
