# SPDX-FileCopyrightText: Copyright (c) 2026 NVIDIA
# CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0

# Shared CMake settings for the samples that use the interactive
# viewer and/or load models. Included by each such chapter's
# CMakeLists.txt, so the chapters still build standalone.

include_guard(GLOBAL)

# ------------------------------------------------------------------
# GLFW: use a system-installed GLFW if there is one; otherwise the
# glfwViewer submodule will build the copy bundled in its 3rdParty/
# directory. glfwViewer only builds its own copy if no target named
# 'glfw_static' exists yet, so we provide one that forwards to the
# system library.
# ------------------------------------------------------------------
option(SAMPLES_USE_SYSTEM_GLFW
  "Use a system-installed GLFW if one is found (instead of building the bundled one)" ON)
if (SAMPLES_USE_SYSTEM_GLFW AND NOT TARGET glfw_static)
  find_package(glfw3 3.3 QUIET)
  if (glfw3_FOUND AND TARGET glfw)
    message(STATUS "Samples: using system GLFW ${glfw3_VERSION}")
    set_target_properties(glfw PROPERTIES IMPORTED_GLOBAL TRUE)
    add_library(glfw_static INTERFACE IMPORTED GLOBAL)
    target_link_libraries(glfw_static INTERFACE glfw)
  else()
    message(STATUS "Samples: no system GLFW found, building the bundled one")
  endif()
endif()

# ------------------------------------------------------------------
# location of the data/ directory with the sample models; baked into
# the executables so that samples find their default models no matter
# which directory they get run from.
# ------------------------------------------------------------------
get_filename_component(SAMPLES_DEFAULT_DATA_DIR
  "${CMAKE_CURRENT_LIST_DIR}/../data" ABSOLUTE)
set(SAMPLES_DATA_DIR "${SAMPLES_DEFAULT_DATA_DIR}" CACHE PATH
  "Directory the samples load their default models from")
