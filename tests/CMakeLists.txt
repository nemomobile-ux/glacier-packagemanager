# The RPM helper changes repositories in a private zypp configuration (ZYPP_CONF), not in /etc/zypp
if(ENABLE_RPM_BACKEND)
	add_test(NAME rpm_repositories COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/rpm-repositories.sh
		$<TARGET_FILE:glacier-packagemanager-rpm-helper> ${CMAKE_CURRENT_BINARY_DIR}/rpm-repositories)
endif()

# The theme icons of the QML exist (needs nemo-theme-glacier)
add_test(NAME theme_icons COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/theme-icons.sh ${CMAKE_SOURCE_DIR})

# The progress notification of a transaction (qmltestrunner, a fake Nemo.Notifications)
find_program(QMLTESTRUNNER qmltestrunner PATHS ${QT6_INSTALL_PREFIX}/${QT6_INSTALL_BINS} /usr/lib64/qt6/bin
    /usr/lib/qt6/bin REQUIRED)

# The package manager page of glacier-settings with a fake package database (qmltestrunner, Nemo.Controls)
add_test(NAME qml_settings_page COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_SOURCE_DIR}/fake-settings
    -input ${CMAKE_CURRENT_SOURCE_DIR}/qml-settings)
set_tests_properties(qml_settings_page PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
add_test(NAME qml_transaction_notification
    COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_SOURCE_DIR}/fake-notifications
        -input ${CMAKE_CURRENT_SOURCE_DIR}/qml)
set_tests_properties(qml_transaction_notification PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

# The pages of the app with a fake package database (qmltestrunner, Nemo.Controls)
add_test(NAME qml_pages COMMAND ${QMLTESTRUNNER} -input ${CMAKE_CURRENT_SOURCE_DIR}/qml-pages)
set_tests_properties(qml_pages PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

# Searches while the user types: only the result of the last query is shown (a fake backend plugin)
find_package(Qt6 COMPONENTS Test REQUIRED)
add_library(fake-backend MODULE search/fakebackend.cpp search/fakebackend.h)
set_target_properties(fake-backend PROPERTIES PREFIX "" OUTPUT_NAME rpm
    LIBRARY_OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/fake-backend)
target_include_directories(fake-backend PRIVATE ${CMAKE_SOURCE_DIR}/lib)
target_link_libraries(fake-backend PRIVATE Qt6::Core Glacier::PackageManager)
add_executable(tst_search search/tst_search.cpp ${CMAKE_SOURCE_DIR}/plugin/database.cpp
    ${CMAKE_SOURCE_DIR}/plugin/database.h ${CMAKE_SOURCE_DIR}/plugin/packagemanagerdbus.cpp
    ${CMAKE_SOURCE_DIR}/plugin/packagemanagerdbus.h)
target_include_directories(tst_search PRIVATE ${CMAKE_SOURCE_DIR}/plugin ${CMAKE_SOURCE_DIR}/lib)
target_link_libraries(tst_search PRIVATE Qt6::Core Qt6::DBus Qt6::Test Glacier::PackageManager)
add_dependencies(tst_search fake-backend)
add_test(NAME search COMMAND tst_search)
set_tests_properties(search PROPERTIES ENVIRONMENT "GLACIER_PM_BACKEND_DIR=${CMAKE_CURRENT_BINARY_DIR}/fake-backend")

# Package requests made before the backend answers: each request gets its own package (the fake backend above)
add_executable(tst_package package/tst_package.cpp ${CMAKE_SOURCE_DIR}/plugin/database.cpp
    ${CMAKE_SOURCE_DIR}/plugin/database.h ${CMAKE_SOURCE_DIR}/plugin/packagemanagerdbus.cpp
    ${CMAKE_SOURCE_DIR}/plugin/packagemanagerdbus.h)
target_include_directories(tst_package PRIVATE ${CMAKE_SOURCE_DIR}/plugin ${CMAKE_SOURCE_DIR}/lib)
target_link_libraries(tst_package PRIVATE Qt6::Core Qt6::DBus Qt6::Test Glacier::PackageManager)
add_dependencies(tst_package fake-backend)
add_test(NAME package COMMAND tst_package)
set_tests_properties(package PROPERTIES ENVIRONMENT "GLACIER_PM_BACKEND_DIR=${CMAKE_CURRENT_BINARY_DIR}/fake-backend")
