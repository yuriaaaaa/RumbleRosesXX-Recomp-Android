# Rumble Roses XX - Windows x64 build of the Android port's game code
# (same rexglue codegen output, same SDK overlays: 2P, ReShade, net play, DLC).
cmake_minimum_required(VERSION 3.25)
# Built by windows/build.sh (Linux cross build with clang 19 + xwin).
project(rrxx_windows LANGUAGES C CXX RC)
set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(RRXX_SOURCE_DIR "" CACHE PATH "android/rrxx")
set(REXSDK_SOURCE_DIR "" CACHE PATH "rexglue-sdk with overlays")
option(RRXX_SKIP_GAME "SDK only" OFF)
option(RRXX_D3D12 "Also build the D3D12 backend" ON)

set(REXGLUE_USE_VULKAN ON CACHE BOOL "" FORCE)
set(REXGLUE_USE_D3D12 ${RRXX_D3D12} CACHE BOOL "" FORCE)
set(REXGLUE_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(REXGLUE_ENABLE_TRACY OFF CACHE BOOL "" FORCE)
set(REXGLUE_ENABLE_PERF_COUNTERS OFF CACHE BOOL "" FORCE)
add_subdirectory("${REXSDK_SOURCE_DIR}" rexglue-sdk)
include("${REXSDK_SOURCE_DIR}/cmake/rexglue_helpers.cmake")
if(RRXX_SKIP_GAME)
  return()
endif()

set(GENERATED_DIR "${RRXX_SOURCE_DIR}/generated/default")
include("${GENERATED_DIR}/sources.cmake")
add_library(rrxx_recomp OBJECT ${GENERATED_SOURCES})
target_include_directories(rrxx_recomp PRIVATE "${RRXX_SOURCE_DIR}" "${RRXX_SOURCE_DIR}/src" "${GENERATED_DIR}")
target_link_libraries(rrxx_recomp PRIVATE rex::runtime)
target_precompile_headers(rrxx_recomp PRIVATE "${GENERATED_DIR}/rrxx_pch.h")
set(SDK_SEMANTICS_FLAGS -fno-strict-aliasing -ffp-model=strict -fno-char8_t)
target_compile_options(rrxx_recomp PRIVATE ${SDK_SEMANTICS_FLAGS} -msse4.1 -Wno-everything)

add_executable(RumbleRosesXX WIN32
  "${RRXX_SOURCE_DIR}/src/main.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/win_glue.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/rrxx.rc")
target_include_directories(RumbleRosesXX PRIVATE
  "${RRXX_SOURCE_DIR}" "${RRXX_SOURCE_DIR}/src" "${GENERATED_DIR}"
  "${REXSDK_SOURCE_DIR}/thirdparty/imgui" "${REXSDK_SOURCE_DIR}/include/renderdoc")
target_compile_options(RumbleRosesXX PRIVATE ${SDK_SEMANTICS_FLAGS} -Wno-unused-parameter -Wno-unused-variable)
target_link_libraries(RumbleRosesXX PRIVATE rrxx_recomp rex::runtime rex::ui)
set(REXGLUE_SHARE_DIR "${REXSDK_SOURCE_DIR}/src/ui")
rexglue_configure_target(RumbleRosesXX GPU_PLUGINS xenos)
