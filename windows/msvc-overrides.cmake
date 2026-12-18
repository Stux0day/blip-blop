# Visual Studio (MSVC) build settings for Blip'n Blop.
# Loaded right after project(blipblop) through -DCMAKE_PROJECT_INCLUDE=<this file>
# by windows/build.ps1, so the shared CMakeLists.txt stays untouched.
# SDL2 and SDL2_mixer are the official Visual C++ development builds unpacked in windows/deps.

set(BB_WIN   "${CMAKE_CURRENT_LIST_DIR}")
set(BB_DEPS  "${CMAKE_CURRENT_LIST_DIR}/deps")
set(BB_SDL2  "${BB_DEPS}/SDL2-2.32.10")
set(BB_MIXER "${BB_DEPS}/SDL2_mixer-2.8.2")

# find_package(SDL2) uses the CMake config shipped with SDL2
set(SDL2_DIR "${BB_SDL2}/cmake" CACHE PATH "" FORCE)

# The code includes <SDL2/SDL.h> and <SDL2/SDL_mixer.h>: build.ps1 copies the headers to deps/include/SDL2
include_directories(SYSTEM "${BB_DEPS}/include")
set(SDL2MIXER_LIBRARIES "${BB_MIXER}/lib/x64/SDL2_mixer.lib" CACHE FILEPATH "" FORCE)

# Static C/C++ runtime (/MT): the game runs without the Visual C++ Redistributable,
# which the SDL DLLs do not use either. The policy level of CMakeLists.txt keeps the
# runtime flag in CMAKE_<LANG>_FLAGS_<CONFIG>; CMAKE_MSVC_RUNTIME_LIBRARY covers newer ones.
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
foreach(lang C CXX)
  foreach(cfg DEBUG RELEASE MINSIZEREL RELWITHDEBINFO)
    string(REPLACE "/MD" "/MT" CMAKE_${lang}_FLAGS_${cfg} "${CMAKE_${lang}_FLAGS_${cfg}}")
  endforeach()
endforeach()
# So nothing from the Visual C++ runtime is copied into the install directory
set(CMAKE_INSTALL_SYSTEM_RUNTIME_LIBS_SKIP TRUE)

# Once the target exists: GUI application (no console window, main() stays the entry point),
# icon, SDL DLLs next to the executable, debugger working directory set to the data folder's parent
cmake_language(DEFER CALL bb_after_targets)
function(bb_after_targets)
  set_target_properties(blipblop PROPERTIES WIN32_EXECUTABLE TRUE)
  target_link_options(blipblop PRIVATE /ENTRY:mainCRTStartup)
  target_sources(blipblop PRIVATE "${BB_WIN}/blipblop.rc")
  add_custom_command(TARGET blipblop POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
      "${BB_SDL2}/lib/x64/SDL2.dll"
      "${BB_MIXER}/lib/x64/SDL2_mixer.dll"
      "$<TARGET_FILE_DIR:blipblop>")
  set_property(TARGET blipblop PROPERTY VS_DEBUGGER_WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}")
endfunction()
