# Siggraph 2026 Course on OptiX and OWL

This repo contains the tutorial/sample code(s) for the 
Siggraph 26 Course on RTX Ray Tracing with OptiX and OWL.

*SLIDES*: Slides from the course (in PDF) are available
to download from google drive, at 
https://drive.google.com/file/d/1myk5sOZXQ5JyWPdYCVj3zkwpj3XDqs6R/view?usp=sharing

*Note*: For best experience, please download the `PBRT landscape` model
in mini format from this link:

https://drive.google.com/file/d/1_opB0ZAS8jDRBRVJXBFbfDbZ5praXAsb/view?usp=sharing

... and place the downloaded file into the `data/` directory of
your clone of this repo, as `data/ls.mini` (that is the name the
samples look for). Steps 2e, 3e, and 4c default to this model; all
other steps work with the small models that ship in `data/`.

# Building and Running

The samples need CMake (>= 3.24), a C++20 compiler, the CUDA toolkit,
and an NVIDIA GPU with a recent (OptiX-capable) driver; the OptiX
headers themselves come with OWL. OWL, miniScene, and the GLFW-based
viewer are pulled in as git submodules:

    git clone --recursive <this repo>
    # or, in an existing clone:
    git submodule update --init --recursive

    mkdir build && cd build
    cmake .. -DCMAKE_BUILD_TYPE=Release
    cmake --build . -j

Each step builds one executable (`c1a-HelloOWL`, `c1b-HelloRayGen`,
..., `c5b-CudaInterOp`). Steps that load a model take its file name
on the command line; by default they load a model from this repo's
`data/` directory. CMake bakes that directory's absolute path into
the executables, so they can be run from any working directory. To
use a different directory, set `-DSAMPLES_DATA_DIR=<path>`.

**GLFW**: the interactive viewer uses a system-installed GLFW (>=
3.3) if CMake can find one (e.g., `libglfw3-dev` on Ubuntu). Otherwise
it builds the copy bundled with the glfwViewer submodule, which on
Linux needs the X11 development packages (e.g., `libxinerama-dev`,
`libxi-dev`, `libxcursor-dev`, `libxrandr-dev`). To always use the
bundled copy, configure with `-DSAMPLES_USE_SYSTEM_GLFW=OFF`.

**Common command-line options** of the interactive samples (2b and
later):

- `[model.mini]`: the model to load (2c to 4c)
- `--camera from.x from.y from.z at.x at.y at.z up.x up.y up.z`
- `-fovy <degrees>`
- `--screenshot <file.png> [--frames N]`: render N frames (default
  1), save the last one, and exit. The images in the per-step READMEs
  were made this way.


# Chapters

This repo is work-in-progress; it is supposed to host the different
tutorial 'chapters' for the upcoming Siggraph 2026 "OptiX and OWL"
course.

progress so far:

# Chapter 1 -- From "hello world" to some first (Test-)Frames

## Step 1a: "Hello OWL" ([Chapter1a-HelloOWL](Chapter1a-HelloOWL/))

Tests basic set-up of OptiX/OWL. Creates an OWL context, prints a
"hello world", then simply exits.
  
Won't do anything useful in itself, but serves as a useful minimum
testing sample: if this one doesn't compile or run then clearly
something is missing in the host set-up: missing or wrong cmake,
compiler, CUDA, etc; wrong version of CUDA, no optix-capable GPU or
driver, etc. 

Shows:

- how to configure a CMake script to include and use OWL

- how to create a OWLContext on a specific GPU

- how to properly clean up and exit

## Step 1b: Hello RayGen ([Chapter1b-HelloRayGen](Chapter1b-HelloRayGen/))

Extends the previous step to create an actual OptiX RayGen program,
launches this, and prints the "Hello World" from within this RayGen
program running on the device.
  
Shows:

- how to write device programs; this sample only generates a single
  (RayGen) device program, but other device programs later on will work
  exactly the same way.
  
- how to use OWLs `embed_ptx()` cmake macro to precompile devicecode
  into PTX, and how to embed that into the executable
  
- how to create a `OWLModule` device code module from embedded PTX code

- how to create a `RayGen` program object for the corresponding device code

- how to launch a raygen program

- some basic functionality available within a raygen program, like querying
  launch index, or doing `printf`s.
  

## Step 1c: Program Data ([Chapter1c-ProgramData](Chapter1c-ProgramData/))

Adds various kinds of program data to our raygen, and shows how to
declare and set that.
  
Shows:

- how to add various kinds of program data to a program (in this case,
  the raygen program, but the same will work for other programs too)
  
- how to use arrays of `OWLVarDecl` to describe this program data to
  OWL (so the app can then set these variables)
  
- how to use `owl<ProgramType>Set()` functions to set program data
  from the host.

- how to use `owlBuildSBT()` to (re-)build a shader binding table
  (SBT) with the proper program data that was set.


## Step 1d: First Buffer, and Rendering of First (Test-)Frame  ([Chapter1d-FirstBufferAndTestFrame](Chapter1d-FirstBufferAndTestFrame/))

Our first sample that actually renders a (test-)frame! 

This sample uses an `OWLBuffer` to hold a frame buffer that then gets
filled in---with a simple test pattern for now---by an appropriately
extended raygen program. This buffer then gets downloaded onto the
host, and saved in a jpeg file on disk.

Shows:

- how to create a (device) buffer of a given size and data type

- how to assign a `OWLBuffer` to a program (in this case, the raygen
  program that needs to write into that)
  
- how OWL can translate from abstract host types like `OWLBuffer` to 
  more low-level device representations (in this case, the device pointer
  that this buffer represents)
  
- how to use `owlBufferGetPointer()` to query a device buffer's device
  address on the host, and then using CUDA interop (`cudaMemcpy()`) to
  copy that buffer's content to host memory.

<img src="Chapter1d-FirstBufferAndTestFrame/result.jpg" width="400" alt="Step 1d result">

## Step 1e: OptiX "Globals" and OWL "Launch Parameters"  ([Chapter1e-OptixGlobalsAndLaunchParams](Chapter1e-OptixGlobalsAndLaunchParams/))

This sample introduces the concept of OptiX per-launch "globals" (data
stored in GPU constant memory rather than in the SBT), and how to use
the OWL "launch params" (`OWLLaunchParams`) to describe and set this
data.

This sample pretty much exactly reproduces the previous sample's
functionality, but stores frame buffer size and pointer in optix
globals rather than in the raygen's program data. This does not
actually buy much in this simple example (we only build the SBT once,
anyway), but storing 'per frame'/'per launch' data outside of the SBT
is an important concept to understand and master going forward (and
way too often sadly neglected when talking about OptiX), so introduced
here early on in a more prominent manner.

Shows:

- how to use a `__constant__ SomeUserType optixLaunchParams;` to make
  per-launch constant data available to all programs. This data is
  "constant" within a given launch, but (unlike the SBT) can actually
  have different values across multiple concurrently running launches,
  and can be changed between different launches without rebuilding the
  SBT.
  
- how to use the `OWLLaunchParams` type to describe per-launch optix
  globals, and how to set them.
  
- how to issue a optix launch with a given set of launch param values.

<img src="Chapter1e-OptixGlobalsAndLaunchParams/result.jpg" width="400" alt="Step 1e result">

# Chapter 2 -- Our First Geometry

## Step 2a: First Geometry ([Chapter2a-FirstGeometry](Chapter2a-FirstGeometry/))

Traces our first rays: a hard-coded triangle mesh, BLAS and TLAS,
closest-hit and miss programs, and a hard-coded camera.

<img src="Chapter2a-FirstGeometry/result.jpg" width="400" alt="Step 2a result">

## Step 2b: Interactive Viewer ([Chapter2b-InteractiveViewer](Chapter2b-InteractiveViewer/))

Moves to an interactive GLFW-based viewer, with per-frame camera and
frame buffer passed through the launch params.

<img src="Chapter2b-InteractiveViewer/result.jpg" width="400" alt="Step 2b result">

## Step 2c: First Real Scene Geometry ([Chapter2c-FirstRealSceneGeometry](Chapter2c-FirstRealSceneGeometry/))

Loads triangle meshes from a `.mini` file (via miniScene) instead of
the hard-coded box.

<img src="Chapter2c-FirstRealSceneGeometry/result.jpg" width="400" alt="Step 2c result">

## Step 2d: Simple Shading ([Chapter2d-SimpleShading](Chapter2d-SimpleShading/))

Per-geometry program data (vertex/index buffers, base color) used for
normal-based shading in the closest-hit program.

<img src="Chapter2d-SimpleShading/result.jpg" width="400" alt="Step 2d result">

## Step 2e: Instances ([Chapter2e-Instances](Chapter2e-Instances/))

One BLAS per unique object, and a TLAS with per-instance transforms.

<img src="Chapter2e-Instances/result.jpg" width="400" alt="Step 2e result">

# Chapter 3 -- Better Shading

## Step 3a: Per-Ray Data ([Chapter3a-PerRayData](Chapter3a-PerRayData/))

Closest-hit programs report hits back to the raygen program through
per-ray data; all shading moves into raygen.

<img src="Chapter3a-PerRayData/result.jpg" width="400" alt="Step 3a result">

## Step 3b: Shadow Rays ([Chapter3b-ShadowRays](Chapter3b-ShadowRays/))

A directional light, and shadow rays traced from each visible surface
point.

<img src="Chapter3b-ShadowRays/result.jpg" width="400" alt="Step 3b result">

## Step 3c: Multiple Ray Types, Any-Hit, and Terminate-Ray ([Chapter3c-MultipleRayTypesAnyHitAndTerminateRay](Chapter3c-MultipleRayTypesAnyHitAndTerminateRay/))

Separate ray types (and PRDs and programs) for primary and shadow
rays; shadow rays stop at the first occluder.

<img src="Chapter3c-MultipleRayTypesAnyHitAndTerminateRay/result.jpg" width="400" alt="Step 3c result">

## Step 3d: Textures ([Chapter3d-Textures](Chapter3d-Textures/))

Materials from the scene: base colors, and color textures via
`OWLTexture`.

<img src="Chapter3d-Textures/result.jpg" width="400" alt="Step 3d result">

## Step 3e: Alpha Textures ([Chapter3e-AlphaTextures](Chapter3e-AlphaTextures/))

Texture transparency (alpha) handled in any-hit programs, for both
primary and shadow rays.

<img src="Chapter3e-AlphaTextures/result.jpg" width="400" alt="Step 3e result">

# Chapter 4 -- Path Tracing

## Step 4a: Diffuse Path Tracing ([Chapter4a-DiffusePathTracing](Chapter4a-DiffusePathTracing/))

A simple path tracer with diffuse bounces and next-event estimation
toward a directional light.

<img src="Chapter4a-DiffusePathTracing/result.jpg" width="400" alt="Step 4a result">

## Step 4b: Accumulation Buffer and Progressive Refinement ([Chapter4b-AccumBufferAndProgressiveRefinement](Chapter4b-AccumBufferAndProgressiveRefinement/))

Accumulates frames so the image converges while the camera is still.

<img src="Chapter4b-AccumBufferAndProgressiveRefinement/result.jpg" width="400" alt="Step 4b result">

## Step 4c: Reflection and Refraction ([Chapter4c-ReflectionRefraction](Chapter4c-ReflectionRefraction/))

Glass/water materials (reflection and refraction) and interpolated
shading normals.

<img src="Chapter4c-ReflectionRefraction/result.jpg" width="400" alt="Step 4c result">

# Chapter 5 -- Advanced Topics

## Step 5a: User Geometry ([Chapter5a-UserGeom](Chapter5a-UserGeom/))

Spheres as user-defined geometry, with bounds and intersection
programs (the "Ray Tracing in One Weekend" scene).

<img src="Chapter5a-UserGeom/result.jpg" width="400" alt="Step 5a result">

## Step 5b: CUDA Interop ([Chapter5b-CudaInterOp](Chapter5b-CudaInterOp/))

CUDA kernels animate the scene directly in OWL buffers every frame,
followed by accel and SBT rebuilds.

<img src="Chapter5b-CudaInterOp/result.jpg" width="400" alt="Step 5b result">

Each step's directory has its own `README.md` describing exactly what
changed relative to the previous step (including a step-by-step
"recipe"), and showing that step's final image.
