cmake_minimum_required(VERSION 3.16)

set(CARBIDEPM_VERSION "1.0.0" CACHE STRING "Version baked into carbide-pm")
set(CARBIDEPM_REVISION "0" CACHE STRING "Packaging revision baked into carbide-pm")

project(carbide-pm
    VERSION ${CARBIDEPM_VERSION}
    LANGUAGES C CXX
)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")

include(CarbidepmThirdparty)
include(CarbidepmOptions)

set(CARBIDE_REPO_URL_SHARED "https://carbide-x64.org/shared/" CACHE STRING "Default shared CDN URL baked into carbide-pm")
set(CARBIDE_REPO_URL_STATIC "https://carbide-x64.org/static/" CACHE STRING "Default static CDN URL baked into carbide-pm")

configure_file(
    src/build_info.cpp.in
    "${CMAKE_CURRENT_BINARY_DIR}/build_info.cpp"
    @ONLY
)

add_executable(carbide-pm
    src/main.cpp
    include/build_info.hpp
    "${CMAKE_CURRENT_BINARY_DIR}/build_info.cpp"
    include/cli_options.hpp
    include/meta_types.hpp
    src/meta_types.cpp
    include/os.hpp
    src/os.cpp
    include/file_ops.hpp
    src/file_ops.cpp
    src/meta_constants.cpp
    include/root_path.hpp
    src/root_path.cpp
    include/user_home.hpp
    src/user_home.cpp
    include/env_launchers.hpp
    src/env_launchers.cpp
    include/string_hash.hpp
    include/target_cmds.hpp
    src/target_cmds.cpp
    include/repository_index.hpp
    src/repository_index.cpp
    include/archive_7z.hpp
    src/archive_7z.cpp
    include/archive_identity.hpp
    src/archive_identity.cpp
    include/meta_reader.hpp
    src/meta_reader.cpp
    include/dep_resolver.hpp
    src/dep_resolver.cpp
    include/progress_cb.hpp
    include/progress_bar.hpp
    src/progress_bar.cpp
    include/http_fetch.hpp
    src/http_fetch.cpp
    include/package_fetcher.hpp
    src/package_fetcher.cpp
    include/unpacker.hpp
    src/unpacker.cpp
    include/payload_hash.hpp
    src/payload_hash.cpp
    include/install_engine.hpp
    src/install_engine.cpp
    include/uninstall_plan.hpp
    src/uninstall_plan.cpp
    include/tree_lock.hpp
    src/tree_lock.cpp
    include/index_signature.hpp
    src/index_signature.cpp
    src/cli_options.cpp
)

target_include_directories(carbide-pm
    PUBLIC
        "${CMAKE_CURRENT_SOURCE_DIR}/include"
)

set_source_files_properties(
    src/env_launchers.cpp
    PROPERTIES
        OBJECT_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/embed/env-launcher.cmd.tmpl"
)

target_compile_definitions(carbide-pm
    PRIVATE
        CARBIDEPM_VERSION="${PROJECT_VERSION}"
        "CARBIDE_REPO_URL_SHARED_DEFAULT=\"${CARBIDE_REPO_URL_SHARED}\""
        "CARBIDE_REPO_URL_STATIC_DEFAULT=\"${CARBIDE_REPO_URL_STATIC}\""
)

target_compile_options(carbide-pm PRIVATE -std=c++26 -freflection)

carbidepm_apply_thirdparty(carbide-pm)
carbidepm_link_dependencies(carbide-pm)

if ( WIN32 )
    enable_language(RC)
    set(CARBIDEPM_ICON "${CMAKE_CURRENT_SOURCE_DIR}/resources/carbidepm.ico")
    set(CARBIDEPM_VERSION_CSV "${PROJECT_VERSION_MAJOR},${PROJECT_VERSION_MINOR},${PROJECT_VERSION_PATCH},0")
    configure_file(
        resources/carbidepm.rc.in
        "${CMAKE_CURRENT_BINARY_DIR}/carbidepm.rc"
        @ONLY
    )
    target_sources(carbide-pm PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/carbidepm.rc")
    set_source_files_properties(
        "${CMAKE_CURRENT_BINARY_DIR}/carbidepm.rc"
        PROPERTIES
            OBJECT_DEPENDS "${CARBIDEPM_ICON}"
    )
endif()

set_target_properties(carbide-pm PROPERTIES OUTPUT_NAME carbide-pm)

install(TARGETS carbide-pm RUNTIME DESTINATION bin)

if ( CARBIDEPM_BUILD_TESTS )
    enable_testing()
    add_subdirectory(tests)
endif()
