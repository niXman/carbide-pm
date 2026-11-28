
option(CARBIDEPM_BUILD_TESTS
    "Build unit tests"
    OFF
)

option(CARBIDEPM_STATIC_EXE
    "Link a fully static Windows executable when cross-compiling with MinGW"
    ON
)

function(carbidepm_apply_dynamic_system_libs target_name)
    if ( NOT (MINGW OR WIN32) )
        return()
    endif()

    target_link_libraries(${target_name}
        PRIVATE
            -Wl,-Bdynamic
            ws2_32
            crypt32
            advapi32
            ole32
            oleaut32
            uuid
            user32
            shell32
    )
endfunction()
