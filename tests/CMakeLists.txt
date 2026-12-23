# The RPM helper changes repositories in a private zypp configuration (ZYPP_CONF), not in /etc/zypp
if(ENABLE_RPM_BACKEND)
	add_test(NAME rpm_repositories COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/rpm-repositories.sh
		$<TARGET_FILE:glacier-packagemanager-rpm-helper> ${CMAKE_CURRENT_BINARY_DIR}/rpm-repositories)
endif()

# The theme icons of the QML exist (needs nemo-theme-glacier)
add_test(NAME theme_icons COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/theme-icons.sh ${CMAKE_SOURCE_DIR})
