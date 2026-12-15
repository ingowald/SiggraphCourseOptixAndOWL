# Step 4b: Accumulation Buffer and Progressive Refinement

Averages successive frames in an **accumulation buffer**, so the
path-traced image converges whenever the camera stands still.

## Recipe: from step 4a to this step

1. add a resize callback
2. allocate (and resize) a buffer for the accum buffer
3. track the frame/accum ID
4. reset accumulation on keyboard input or in `cameraChanged()` (and
   on resize)

## What's new relative to 4a

- **Launch params**: the frame buffer gets a `vec3f *accum` buffer and
  an `int accumID` (how many frames have been accumulated so far),
  next to the RGBA8 `color` pointer. `accumID` also replaces `frameID`
  as the RNG seed.
- **Host**:
  - `resize()` override: creates the accum buffer (`OWL_FLOAT3`) on
    the first call and `owlBufferResize()`s it after that. Any resize
    restarts accumulation.
  - `cameraChanged()` override: resets `accumID` to 0 whenever the
    camera moves. Toggling path tracing with **space** also resets it.
  - `render()` skips frames until the accum buffer exists, then passes
    `accumID++` in the launch params.
  - The first-frame JPEG dump is gone (a single frame would be noisy
    anyway).
- **Raygen**: computes the path's radiance as before, then either
  writes it to the accum buffer (`accumID == 0`) or adds to it,
  divides by `accumID+1`, and only *then* applies gamma, clamping, and
  RGBA8 conversion.
- Rays that miss everything now see a sky gradient, like in Pete
  Shirley's "Ray Tracing in One Weekend", instead of flat gray.

## Result

![final image of this step](result.jpg)

(512 accumulated frames.)
