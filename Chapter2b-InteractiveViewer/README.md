# Step 2b: Interactive Viewer

Same scene as 2a, now in an interactive window with a real camera that
you can move with the mouse.

## Recipe: from step 2a to this step

1. derive the sample from the `OWLViewer` base class
2. separate pipeline setup (`buildPipeline()`) from scene setup
   (`buildSceneGeometry()`)
3. use `OWLViewer::fbPointer` and `OWLViewer::fbSize`. These are CUDA
   managed memory, so we don't need our own frame buffer any more.
   Note `fb` is now a *pointer*, not a *buffer*, so the launch-param
   var type changes to `OWL_RAW_POINTER`
4. get the camera from the viewer (origin, lower-left, horizontal,
   vertical)
5. add the camera to the launch params, and set it in `render()` every
   frame

## What's new relative to 2a

- **Viewer**: the sample derives `SampleViewer` from
  `owl::viewer::OWLViewer` (from the `glfwViewer` submodule; CMake now
  links `owlViewer-config` and `owlGLFWViewer` instead of
  `stb_image`).
  - setup is split into `buildPipeline()` (context, module, programs,
    types) and `buildSceneGeometry()` (geometry, BLAS, TLAS, SBT)
  - `render()` is overridden and called by the viewer every frame
- **Frame buffer**: the sample no longer owns a frame buffer. It
  renders into the viewer's `fbPointer` (CUDA managed memory) of size
  `fbSize`. Because that's a plain pointer rather than an `OWLBuffer`,
  the `fb.data` launch param changes from `OWL_BUFPTR` to
  `OWL_RAW_POINTER` and is set with `owlParamsSetPointer()`.
- **Camera**: the launch params gain a `camera` struct (`position`,
  `dir_00`, `dir_du`, `dir_dv`), filled every frame from
  `getSimplifiedCamera()`. The raygen program uses it instead of the
  hard-coded camera.
- **Per-frame updates**: frame buffer, world, and camera are all set
  in the launch params in `render()`, so nothing in the SBT has to be
  rebuilt when the camera moves or the window gets resized.
- **Camera setup** in `main()`: `setCameraOrientation()` (from, at,
  up, fovy), `setWorldScale()`, and `enableFlyMode()` /
  `enableInspectMode()`.
- The first rendered frame is still saved to
  `Chapter2b_InteractiveViewer.jpg`. Managed memory can be read
  directly on the host.
- Cosmetic: the background is now light gray.

## Result

![final image of this step](result.jpg)
