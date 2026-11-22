cmake_minimum_required(VERSION 3.16)

project(utils LANGUAGES C CXX)

# Acknowledge variables injected by the Nix cmake build hook to suppress warnings.
option(BUILD_TESTING "Build tests" OFF)
set(CMAKE_EXPORT_NO_PACKAGE_REGISTRY ON)

find_package(Qt6 REQUIRED COMPONENTS Core Qml Gui Network Quick Widgets)
find_package(KF6IconThemes REQUIRED)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_INSTALL_RPATH "$ORIGIN")
set(CMAKE_AUTOMOC ON)
qt_policy(SET QTP0001 NEW)

# nix workaround
if (CMAKE_EXPORT_COMPILE_COMMANDS)
	set(CMAKE_CXX_STANDARD_INCLUDE_DIRECTORIES ${CMAKE_CXX_IMPLICIT_INCLUDE_DIRECTORIES})
endif()

# Wayland screencopy protocol
find_package(PkgConfig REQUIRED)
pkg_check_modules(WAYLAND_CLIENT REQUIRED wayland-client)
pkg_check_modules(PIPEWIRE REQUIRED libpipewire-0.3)
find_program(WAYLAND_SCANNER wayland-scanner REQUIRED)

if (NOT DEFINED WLR_PROTOCOLS_DIR)
	message(FATAL_ERROR "WLR_PROTOCOLS_DIR must be set to the wlr-protocols share directory")
endif()

set(SCREENCOPY_XML "${WLR_PROTOCOLS_DIR}/unstable/wlr-screencopy-unstable-v1.xml")

set(SCREENCOPY_HEADER "${CMAKE_CURRENT_BINARY_DIR}/wlr-screencopy-client-protocol.h")
set(SCREENCOPY_SOURCE "${CMAKE_CURRENT_BINARY_DIR}/wlr-screencopy-protocol.c")

add_custom_command(
	OUTPUT "${SCREENCOPY_HEADER}"
	COMMAND "${WAYLAND_SCANNER}" client-header "${SCREENCOPY_XML}" "${SCREENCOPY_HEADER}"
	DEPENDS "${SCREENCOPY_XML}"
	COMMENT "Generating wlr-screencopy client header"
)

add_custom_command(
	OUTPUT "${SCREENCOPY_SOURCE}"
	COMMAND "${WAYLAND_SCANNER}" private-code "${SCREENCOPY_XML}" "${SCREENCOPY_SOURCE}"
	DEPENDS "${SCREENCOPY_XML}"
	COMMENT "Generating wlr-screencopy protocol source"
)

set_source_files_properties("${SCREENCOPY_SOURCE}" PROPERTIES LANGUAGE C)

add_library(nixiutils SHARED
	utilsplugin.cpp
	audiospectrum.cpp audiospectrum.h
	clipboard.cpp clipboard.h
	davutils.cpp davutils.h
	cachedimage.cpp cachedimage.h
	httprequest.cpp httprequest.h
	systemstats.cpp systemstats.h
	themeutils.cpp themeutils.h
	schemeicon.cpp schemeicon.h
	screenshotter.cpp screenshotter.h
	screenshotprovider.cpp screenshotprovider.h
	"${SCREENCOPY_SOURCE}"
)

# screenshotter.cpp includes the generated header — make the dependency explicit
set_source_files_properties(screenshotter.cpp PROPERTIES
	OBJECT_DEPENDS "${SCREENCOPY_HEADER}"
)

target_include_directories(nixiutils PRIVATE
	${WAYLAND_CLIENT_INCLUDE_DIRS}
	${PIPEWIRE_INCLUDE_DIRS}
	${CMAKE_CURRENT_BINARY_DIR}
)

target_link_libraries(nixiutils
	Qt6::Qml Qt6::Gui Qt6::Core Qt6::Network Qt6::Quick Qt6::Widgets KF6::IconThemes
	${WAYLAND_CLIENT_LIBRARIES}
	${PIPEWIRE_LIBRARIES}
)

add_executable(nixi-share-picker sharepicker.cpp)

target_link_libraries(nixi-share-picker Qt6::Core Qt6::Network)

install(TARGETS nixiutils DESTINATION lib/qt-6/qml/NixiUtils)
install(FILES qmldir NoTabTextArea.qml DESTINATION lib/qt-6/qml/NixiUtils)
install(TARGETS nixi-share-picker DESTINATION bin)
