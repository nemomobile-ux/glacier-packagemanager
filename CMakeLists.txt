cmake_minimum_required(VERSION 3.10.0)

project(glacier-packagemanager
	VERSION 0.2.0
	DESCRIPTION "The Glacier package manager")

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_INSTALL_PREFIX "/usr" CACHE PATH "..." FORCE)

set(PACKAGE_BACKEND "empty")

include(FeatureSummary)
include(GNUInstallDirs)

find_package(Qt6 COMPONENTS Gui Qml Quick LinguistTools REQUIRED)
find_package(Glacier 0.8.0 COMPONENTS App REQUIRED)
find_package(PkgConfig)

option(BUILD_SETTINGS_PLUGIN "Build Glacier Settings plugin" ON)
option(BUILD_TESTS "Build the tests" OFF)

add_subdirectory(lib)
add_subdirectory(src)
add_subdirectory(plugin)
if(BUILD_SETTINGS_PLUGIN)
    add_subdirectory(settingsplugin)
endif()
#add_subdirectory(pamac)
if(BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

# Translations
file(GLOB TS_FILES translations/*.ts)
qt_add_translation(QM_FILES ${TS_FILES})
add_custom_target(translations DEPENDS ${QM_FILES})
add_dependencies(glacier-packagemanager translations)

install(FILES ${QM_FILES}
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-packagemanager/translations)

install(FILES glacier-packagemanager.desktop
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/applications)
install(FILES glacier-packagemanager.png
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-packagemanager/images)
install(FILES org.nemomobile.glacier.packagemanager.policy
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/polkit-1/actions)
install(FILES org.nemomobile.glacier.packagemanager.service
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/dbus-1/services)
