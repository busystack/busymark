# Project-level configuration.
cmake_minimum_required(VERSION 3.13)
project(runner LANGUAGES CXX)

include(cmake/BundleInstall.cmake)

# The name of the executable created for the application. Change this to change
# the on-disk name of your application.
set(BINARY_NAME "busymark")
# The unique GTK application identifier for this application. See:
# https://wiki.gnome.org/HowDoI/ChooseApplicationID
set(APPLICATION_ID "io.busystack.busymark")

# Explicitly opt in to modern CMake behaviors to avoid warnings with recent
# versions of CMake.
cmake_policy(SET CMP0063 NEW)

# Load bundled libraries from the lib/ directory relative to the binary.
set(CMAKE_INSTALL_RPATH "$ORIGIN/lib")

# Root filesystem for cross-building.
if(FLUTTER_TARGET_PLATFORM_SYSROOT)
  set(CMAKE_SYSROOT ${FLUTTER_TARGET_PLATFORM_SYSROOT})
  set(CMAKE_FIND_ROOT_PATH ${CMAKE_SYSROOT})
  set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
  set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
  set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
  set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
endif()

# Define build configuration options.
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE "Debug" CACHE
    STRING "Flutter build mode" FORCE)
  set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
    "Debug" "Profile" "Release")
endif()

# Compilation settings that should be applied to most targets.
#
# Be cautious about adding new options here, as plugins use this function by
# default. In most cases, you should add new options to specific targets instead
# of modifying this function.
function(APPLY_STANDARD_SETTINGS TARGET)
  target_compile_features(${TARGET} PUBLIC cxx_std_14)
  target_compile_options(${TARGET} PRIVATE -Wall -Werror)
  target_compile_options(${TARGET} PRIVATE "$<$<NOT:$<CONFIG:Debug>>:-O3>")
  target_compile_definitions(${TARGET} PRIVATE "$<$<NOT:$<CONFIG:Debug>>:NDEBUG>")
endfunction()

# Flutter library and tool build rules.
set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")
add_subdirectory(${FLUTTER_MANAGED_DIR})

# System-level dependencies.
find_package(PkgConfig REQUIRED)
pkg_check_modules(GTK REQUIRED IMPORTED_TARGET gtk+-3.0)
pkg_check_modules(XCB REQUIRED IMPORTED_TARGET xcb)
pkg_check_modules(HANDY REQUIRED IMPORTED_TARGET libhandy-1)
pkg_check_modules(LIBSECRET REQUIRED IMPORTED_TARGET libsecret-1)
pkg_check_modules(WEBKIT REQUIRED IMPORTED_TARGET webkit2gtk-4.1)
pkg_check_modules(GSTREAMER REQUIRED IMPORTED_TARGET gstreamer-1.0)

# Application build; see runner/CMakeLists.txt.
add_subdirectory("runner")

# Run the Flutter tool portions of the build. This must not be removed.
add_dependencies(${BINARY_NAME} flutter_assemble)

# BusyMark bundles a pinned static Typst compiler for deterministic PDF export.
# The preparation script verifies the upstream release checksum before the
# compiler becomes part of the application bundle.
set(TYPST_BUNDLE_DIR "${CMAKE_BINARY_DIR}/typst/linux-${CMAKE_SYSTEM_PROCESSOR}")
set(TYPST_EXECUTABLE "${TYPST_BUNDLE_DIR}/typst")
set(TYPST_LICENSE "${TYPST_BUNDLE_DIR}/LICENSE")
set(TYPST_NOTICE "${TYPST_BUNDLE_DIR}/NOTICE")
set(TYPST_VERSION_FILE "${TYPST_BUNDLE_DIR}/VERSION")
add_custom_command(
  OUTPUT
    "${TYPST_EXECUTABLE}"
    "${TYPST_LICENSE}"
    "${TYPST_NOTICE}"
    "${TYPST_VERSION_FILE}"
  COMMAND
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/fetch_typst.sh"
    "${TYPST_BUNDLE_DIR}"
    "${CMAKE_SYSTEM_PROCESSOR}"
  DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/../tools/fetch_typst.sh"
  COMMENT "Preparing pinned Typst compiler for PDF export"
  VERBATIM
)
add_custom_target(busymark_typst ALL
  DEPENDS
    "${TYPST_EXECUTABLE}"
    "${TYPST_LICENSE}"
    "${TYPST_NOTICE}"
    "${TYPST_VERSION_FILE}"
)
add_dependencies(${BINARY_NAME} busymark_typst)

# Bundle Noto families for controlled PDF typography and script fallback.
# Font discovery at runtime is restricted to this directory, never host fonts.
find_path(BUSYMARK_NOTO_FONT_DIR NAMES NotoSans-Regular.ttf
  HINTS "$ENV{CRAFT_STAGE}/usr/share/fonts/truetype/noto"
  PATHS "/usr/share/fonts/truetype/noto")
foreach(FONT NotoSans-Regular.ttf NotoSans-Bold.ttf NotoSerif-Regular.ttf NotoSerif-Bold.ttf NotoSansMono-Regular.ttf)
  if(NOT EXISTS "${BUSYMARK_NOTO_FONT_DIR}/${FONT}")
    message(FATAL_ERROR "PDF fonts missing: ${FONT}. Install fonts-noto-core and fonts-noto-mono or set BUSYMARK_NOTO_FONT_DIR.")
  endif()
endforeach()

# Offline visualization engines and the pinned D2 CLI. JavaScript is bundled
# at build time; Node.js is not installed in or required by the application.
set(VISUALIZATION_WEB_DIR "${CMAKE_BINARY_DIR}/visualization/web")
set(VISUALIZATION_WEB_VERSION "${VISUALIZATION_WEB_DIR}/VERSION")
set(VISUALIZATION_WEB_HARNESS "${VISUALIZATION_WEB_DIR}/harness.html")
set(VISUALIZATION_WEB_BOOTSTRAP "${VISUALIZATION_WEB_DIR}/bootstrap.js")
set(VISUALIZATION_WEB_ENGINES "${VISUALIZATION_WEB_DIR}/render-engines.js")
set(VISUALIZATION_WEB_OPERATION_ENGINES
  "${VISUALIZATION_WEB_DIR}/mermaid-engine.js"
  "${VISUALIZATION_WEB_DIR}/plantuml-engine.js"
  "${VISUALIZATION_WEB_DIR}/openapi-engine.js"
  "${VISUALIZATION_WEB_DIR}/math-engine.js"
)
set(VISUALIZATION_WEB_SCALAR "${VISUALIZATION_WEB_DIR}/scalar.js")
set(VISUALIZATION_WEB_VIZ "${VISUALIZATION_WEB_DIR}/viz-global.js")
add_custom_command(
  OUTPUT
    "${VISUALIZATION_WEB_VERSION}"
    "${VISUALIZATION_WEB_HARNESS}"
    "${VISUALIZATION_WEB_BOOTSTRAP}"
    "${VISUALIZATION_WEB_ENGINES}"
    ${VISUALIZATION_WEB_OPERATION_ENGINES}
    "${VISUALIZATION_WEB_SCALAR}"
    "${VISUALIZATION_WEB_VIZ}"
  COMMAND
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/fetch_visualization_web.sh"
    "${VISUALIZATION_WEB_DIR}"
  DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/fetch_visualization_web.sh"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/package.json"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/package-lock.json"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/render_engines.js"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/mermaid_renderer.js"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/plantuml_renderer.js"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/openapi_renderer.js"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/mathjax_renderer.js"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/verify_published_package.py"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/build_render_engines.js"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/reference.js"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/bootstrap.js"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/harness.html"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/reference.html"
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/visualization/generate_notices.js"
  COMMENT "Preparing pinned offline visualization web engines"
  VERBATIM
)
add_custom_target(busymark_visualization_web ALL
  DEPENDS
    "${VISUALIZATION_WEB_VERSION}"
    "${VISUALIZATION_WEB_HARNESS}"
    "${VISUALIZATION_WEB_BOOTSTRAP}"
    "${VISUALIZATION_WEB_ENGINES}"
    ${VISUALIZATION_WEB_OPERATION_ENGINES}
    "${VISUALIZATION_WEB_SCALAR}"
    "${VISUALIZATION_WEB_VIZ}"
)
add_dependencies(${BINARY_NAME} busymark_visualization_web)

set(D2_BUNDLE_DIR "${CMAKE_BINARY_DIR}/d2/linux-${CMAKE_SYSTEM_PROCESSOR}")
set(D2_EXECUTABLE "${D2_BUNDLE_DIR}/d2")
set(D2_VERSION_FILE "${D2_BUNDLE_DIR}/VERSION")
set(D2_LICENSE "${D2_BUNDLE_DIR}/LICENSE.txt")
set(D2_NOTICE "${D2_BUNDLE_DIR}/NOTICE")
add_custom_command(
  OUTPUT
    "${D2_EXECUTABLE}"
    "${D2_VERSION_FILE}"
    "${D2_LICENSE}"
    "${D2_NOTICE}"
  COMMAND
    "${CMAKE_CURRENT_SOURCE_DIR}/../tools/fetch_d2.sh"
    "${D2_BUNDLE_DIR}"
    "${CMAKE_SYSTEM_PROCESSOR}"
  DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/../tools/fetch_d2.sh"
  COMMENT "Preparing checksum-pinned D2 renderer"
  VERBATIM
)
add_custom_target(busymark_d2 ALL
  DEPENDS
    "${D2_EXECUTABLE}"
    "${D2_VERSION_FILE}"
    "${D2_LICENSE}"
    "${D2_NOTICE}"
)
add_dependencies(${BINARY_NAME} busymark_d2)

# Only the install-generated bundle's copy of the executable will launch
# correctly, since the resources must in the right relative locations. To avoid
# people trying to run the unbundled copy, put it in a subdirectory instead of
# the default top-level location.
set_target_properties(${BINARY_NAME}
  PROPERTIES
  RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/intermediates_do_not_run"
)


# Generated plugin build rules, which manage building the plugins and adding
# them to the application.
# The transitive Android path provider brings in JNI. Linux uses its own
# path provider and has no JVM integration. Skip optional JNI discovery so
# a developer or runner JDK cannot become a bundle dependency.
set(CMAKE_DISABLE_FIND_PACKAGE_JNI TRUE)
include(flutter/generated_plugins.cmake)

# Configure upstream plugin builds through CMake's supported target properties.
# No downstream binary patching is needed during package staging.
foreach(plugin IN LISTS FLUTTER_PLUGIN_LIST)
  if(TARGET ${plugin}_plugin)
    set_target_properties(${plugin}_plugin PROPERTIES
      INSTALL_RPATH "$ORIGIN"
      BUILD_WITH_INSTALL_RPATH TRUE
      INSTALL_RPATH_USE_LINK_PATH FALSE)
  endif()
endforeach()



# === Installation ===
# By default, "installing" just makes a relocatable bundle in the build
# directory.

busymark_clean_default_bundle()

set(INSTALL_BUNDLE_DATA_DIR "${CMAKE_INSTALL_PREFIX}/data")
set(INSTALL_BUNDLE_LIB_DIR "${CMAKE_INSTALL_PREFIX}/lib")
set(BUSYSTACK_GIT_HELPER_INSTALL_DIR libexec/busymark)
find_package(Python3 REQUIRED COMPONENTS Interpreter)
set(PACKAGE_CONFIG "${CMAKE_CURRENT_SOURCE_DIR}/../.dart_tool/package_config.json")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${PACKAGE_CONFIG}")
execute_process(
  COMMAND "${Python3_EXECUTABLE}" "${CMAKE_CURRENT_SOURCE_DIR}/../tools/package_root.py"
          busystack_git --config "${PACKAGE_CONFIG}"
  RESULT_VARIABLE BUSYSTACK_GIT_RESOLUTION
  OUTPUT_VARIABLE BUSYSTACK_GIT_ROOT
  OUTPUT_STRIP_TRAILING_WHITESPACE)
if(NOT BUSYSTACK_GIT_RESOLUTION STREQUAL "0")
  message(FATAL_ERROR "Could not resolve busystack_git. Run flutter pub get first.")
endif()
add_subdirectory("${BUSYSTACK_GIT_ROOT}/native" "${CMAKE_BINARY_DIR}/busystack_git")

install(PROGRAMS "${TYPST_EXECUTABLE}"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/libexec/busymark"
  COMPONENT Runtime)

install(DIRECTORY "${BUSYMARK_NOTO_FONT_DIR}/"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/busymark/fonts"
  COMPONENT Runtime FILES_MATCHING PATTERN "Noto*.ttf")
foreach(FONT_PACKAGE fonts-noto-core fonts-noto-mono)
  find_file(${FONT_PACKAGE}_LICENSE NAMES copyright
    HINTS "$ENV{CRAFT_STAGE}/usr/share/doc/${FONT_PACKAGE}"
    PATHS "/usr/share/doc/${FONT_PACKAGE}" NO_DEFAULT_PATH)
  if(${FONT_PACKAGE}_LICENSE)
    install(FILES "${${FONT_PACKAGE}_LICENSE}"
      DESTINATION "${CMAKE_INSTALL_PREFIX}/share/licenses/${FONT_PACKAGE}" COMPONENT Runtime)
  endif()
endforeach()
install(FILES "${TYPST_LICENSE}" "${TYPST_NOTICE}" "${TYPST_VERSION_FILE}"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/licenses/typst"
  COMPONENT Runtime)

install(PROGRAMS "${D2_EXECUTABLE}"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/libexec/busymark"
  COMPONENT Runtime)

install(FILES
  "${D2_LICENSE}"
  "${D2_NOTICE}"
  "${D2_VERSION_FILE}"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/licenses/d2"
  COMPONENT Runtime)

install(DIRECTORY "${VISUALIZATION_WEB_DIR}/"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/busymark/visualization"
  COMPONENT Runtime)

# The ordinary package contains catalog metadata and licensing only. Language
# pairs are installed explicitly into persistent application data.
install(DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../assets/spelling/"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/busymark/spelling"
  COMPONENT Runtime
  PATTERN "*.aff" EXCLUDE
  PATTERN "*.dic" EXCLUDE)

# Native-code dependency notices must travel with the relocatable application;
# references to source-tree paths are not sufficient in a packaged install.
install(FILES
  "${CMAKE_CURRENT_SOURCE_DIR}/../packages/busymark_spellcheck_native/LICENSE"
  "${CMAKE_CURRENT_SOURCE_DIR}/../packages/busymark_spellcheck_native/DEPENDENCIES.md"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/licenses/busymark-spellcheck"
  COMPONENT Runtime)
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/../LICENSE"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/licenses/busymark-spellcheck"
  RENAME "Apache-2.0.txt"
  COMPONENT Runtime)
install(DIRECTORY
  "${CMAKE_CURRENT_SOURCE_DIR}/../packages/busymark_spellcheck_native/third_party/hunspell/licenses/"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/licenses/busymark-spellcheck/hunspell"
  COMPONENT Runtime)

install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime)

install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/io.busystack.busymark.desktop"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/applications"
  COMPONENT Runtime)

install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/io.busystack.busymark.metainfo.xml"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/metainfo"
  COMPONENT Runtime)

install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/../assets/branding/busymark_logo.svg"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/share/icons/hicolor/scalable/apps"
  RENAME "io.busystack.busymark.svg"
  COMPONENT Runtime)

install(FILES "${FLUTTER_ICU_DATA_FILE}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

foreach(bundled_library ${PLUGIN_BUNDLED_LIBRARIES})
  install(FILES "${bundled_library}"
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endforeach(bundled_library)

# Copy the native assets provided by the build.dart from all packages.
set(NATIVE_ASSETS_DIR "${PROJECT_BUILD_DIR}native_assets/linux/")
install(DIRECTORY "${NATIVE_ASSETS_DIR}"
   DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
   COMPONENT Runtime)

# Fully re-copy the assets directory on each build to avoid having stale files
# from a previous install.
set(FLUTTER_ASSET_DIR_NAME "flutter_assets")
install(CODE "
  file(REMOVE_RECURSE \"${INSTALL_BUNDLE_DATA_DIR}/${FLUTTER_ASSET_DIR_NAME}\")
  " COMPONENT Runtime)
install(DIRECTORY "${PROJECT_BUILD_DIR}/${FLUTTER_ASSET_DIR_NAME}"
  DESTINATION "${INSTALL_BUNDLE_DATA_DIR}" COMPONENT Runtime)

# Install the AOT library on non-Debug builds only.
if(NOT CMAKE_BUILD_TYPE MATCHES "Debug")
  install(FILES "${AOT_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endif()
