# Step 1d: First Buffer, and Rendering of a First (Test-)Frame

The first sample that produces an image. The raygen program writes a
test pattern into a frame buffer, the host downloads it and saves it
as `Chapter1d_FirstBufferAndTestFrame.jpg`.

## Recipe: from step 1c to this step

1. create an `OWLBuffer` for the frame buffer
2. set the actual buffer size and pointer in the raygen data
3. change the raygen to write a test pattern
4. make the raygen launch dimensions match the frame buffer size
5. copy the frame buffer down to the host (or use a managed buffer)
6. write the image with stb

## What's new relative to 1c

- **`RayGenData`** drops all the dummy members and now holds a frame
  buffer: `vec2i size` plus a `uint32_t *data` pixel pointer.
- **Buffers**: `owlDeviceBufferCreate(owl, OWL_INT, w*h, nullptr)`
  creates a device buffer, and `owlRayGenSetBuffer(rg, "fb.data", fb)`
  assigns it. OWL translates the `OWLBuffer` handle into that buffer's
  device address in the SBT (the `OWL_BUFPTR` var type).
- **Raygen**: launched with the frame buffer's dimensions
  (`owlRayGenLaunch2D(rg, fbSize.x, fbSize.y)`). Each thread computes
  an RGBA8 test-pattern value for its pixel and writes it.
- **Downloading results**: `owlBufferGetPointer(fb, 0)` returns the
  device pointer, and a plain `cudaMemcpy()` copies the pixels to the
  host. OWL and CUDA interoperate directly.
- **Saving the image**: `stbi_write_jpg()`. CMake pulls in the
  `stb_image` target from `submodules/glfwViewer/3rdParty`.

## Result

![final image of this step](result.jpg)
