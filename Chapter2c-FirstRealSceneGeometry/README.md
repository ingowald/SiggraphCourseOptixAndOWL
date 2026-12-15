# Step 2c: First Real Scene Geometry

Replaces the hard-coded box with triangle meshes loaded from a file,
using the `miniScene` library.

## Recipe: from step 2b to this step

1. include and load a miniScene
2. replace the hard-coded triangle mesh with one geom per miniScene
   mesh
3. update the camera to the miniScene's bounds

## What's new relative to 2b

- **CMake** adds the `miniScene` submodule and links against it.
- **Loading**: `mini::Scene::load(fileName)`. The default is
  `owls.mini` in the repo's `data/` directory. CMake passes that
  directory's absolute path in as `SAMPLES_DATA_DIR`, so this works
  from any working directory. Any other `.mini` file can be passed on
  the command line.
- **Building geometry from the scene**: for now the sample takes only
  the **first instance's object** (and ignores that instance's
  transform). It creates one OWL triangles geom per `mini::Mesh` in
  that object, and puts all of these geoms into a single BLAS. Scenes
  with more than one instance are rejected; step 2e adds instancing.
- **Buffer lifetime**: vertex and index buffers are released right
  after they're assigned. The geom keeps its own reference.
- **Camera**: an automatic camera derived from the scene's bounding
  box, or one set explicitly with `--camera from.xyz at.xyz up.xyz`
  and `-fovy <degrees>`.
- **Device**: adds a simple `sqrt()` "gamma correction" in the
  closest-hit program.

## Running

    ./c2c-FirstRealSceneGeometry [scene.mini] [--camera fx fy fz ax ay az ux uy uz] [-fovy deg]
                                 [--screenshot out.png [--frames N]]

## Result

![final image of this step](result.jpg)
