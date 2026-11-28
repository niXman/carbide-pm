
# headers are in <root>/include. an empty root leaves the compiler's default include paths.
function(_carbide_add_include_root target_name root_value)
    if ( NOT root_value )
        return()
    endif()

    target_include_directories(${target_name}
        PRIVATE
            "${root_value}/include"
    )
endfunction()

function(carbidepm_apply_thirdparty target_name)
    _carbide_add_include_root(${target_name} "${CARBIDEPM_JSONREFL_ROOT}")
    _carbide_add_include_root(${target_name} "${CARBIDEPM_CMDARGS_ROOT}")
endfunction()

function(carbidepm_link_dependencies target_name)
    if ( CARBIDEPM_STATIC_EXE AND (MINGW OR (WIN32 AND CMAKE_CXX_COMPILER_ID STREQUAL "GNU")) )
        set(OPENSSL_USE_STATIC_LIBS TRUE)
        set(ZLIB_USE_STATIC_LIBS TRUE)
    endif()

    find_package(boost_system CONFIG REQUIRED)

    target_link_libraries(${target_name}
        PRIVATE
            Boost::system
    )

    find_package(ZLIB REQUIRED)
    find_package(OpenSSL REQUIRED)

    # libcrypto.a (openssl + zlib) needs -lz after -lcrypto; GNU ld is single-pass.
    target_link_libraries(${target_name}
        PRIVATE
            OpenSSL::SSL
            OpenSSL::Crypto
            ZLIB::ZLIB
    )

    find_path(LIB7ZIP_INCLUDE_DIR
        NAMES 7z.h
        HINTS ${CMAKE_PREFIX_PATH} ${CMAKE_FIND_ROOT_PATH}
        PATH_SUFFIXES include/7zip include
    )

    if ( CARBIDEPM_STATIC_EXE )
        find_library(LIB7ZIP_LIBRARY
            NAMES 7zip lib7zip
            HINTS ${CMAKE_PREFIX_PATH} ${CMAKE_FIND_ROOT_PATH}
            PATH_SUFFIXES lib
        )
    else()
        find_library(LIB7ZIP_LIBRARY
            NAMES lib7zip 7zip
            HINTS ${CMAKE_PREFIX_PATH} ${CMAKE_FIND_ROOT_PATH}
            PATH_SUFFIXES lib
        )
    endif()

    if ( LIB7ZIP_INCLUDE_DIR AND LIB7ZIP_LIBRARY )
        target_include_directories(${target_name}
            PRIVATE
                ${LIB7ZIP_INCLUDE_DIR}
        )

        target_link_libraries(${target_name}
            PRIVATE
                ${LIB7ZIP_LIBRARY}
        )
    else()
        if ( NOT CARBIDE_7ZIP_C_ROOT )
            find_path(CARBIDE_7ZIP_C_ROOT
                NAMES 7z.h
                HINTS
                    ENV CARBIDE_7ZIP_C_ROOT
                    /carbide-x64/sources/archivers/7zip-26.01/C
            )
        endif()

        if ( NOT CARBIDE_7ZIP_C_ROOT )
            message(FATAL_ERROR
                "lib7zip not found. Set CMAKE_PREFIX_PATH to a carbide prefix "
                "or CARBIDE_7ZIP_C_ROOT to the 7-Zip C SDK directory.")
        endif()

        set(sdk_c "${CARBIDE_7ZIP_C_ROOT}")
        if ( NOT TARGET carbide_7zip_c )
            add_library(carbide_7zip_c STATIC
                "${sdk_c}/Bcj2.c"
                "${sdk_c}/Bra.c"
                "${sdk_c}/Bra86.c"
                "${sdk_c}/BraIA64.c"
                "${sdk_c}/CpuArch.c"
                "${sdk_c}/Delta.c"
                "${sdk_c}/Lzma2Dec.c"
                "${sdk_c}/LzmaDec.c"
                "${sdk_c}/Ppmd7.c"
                "${sdk_c}/Ppmd7Dec.c"
                "${sdk_c}/7zAlloc.c"
                "${sdk_c}/7zArcIn.c"
                "${sdk_c}/7zBuf.c"
                "${sdk_c}/7zBuf2.c"
                "${sdk_c}/7zCrc.c"
                "${sdk_c}/7zCrcOpt.c"
                "${sdk_c}/7zDec.c"
                "${sdk_c}/7zFile.c"
                "${sdk_c}/7zStream.c"
            )
            set_target_properties(carbide_7zip_c PROPERTIES POSITION_INDEPENDENT_CODE ON)
            target_include_directories(carbide_7zip_c PUBLIC "${sdk_c}")
            target_compile_definitions(carbide_7zip_c
                PRIVATE
                    Z7_PPMD_SUPPORT
                    Z7_EXTRACT_ONLY
                    _FILE_OFFSET_BITS=64
                    _LARGEFILE_SOURCE
            )
            target_compile_options(carbide_7zip_c PRIVATE -w)
        endif()
        target_link_libraries(${target_name} PRIVATE carbide_7zip_c)
    endif()

    if ( CARBIDEPM_STATIC_EXE AND (MINGW OR (WIN32 AND CMAKE_CXX_COMPILER_ID STREQUAL "GNU")) )
        carbidepm_apply_dynamic_system_libs(${target_name})
        # g++ appends -lstdc++ after CMake libs; force archives at the end of the link line.
        target_link_libraries(${target_name}
            PRIVATE
                -static-libgcc
                -Wl,-Bstatic
                -lstdc++
                -lmcfgthread
                -lgcc
                -lgcc_eh
                -Wl,-Bdynamic
        )
    elseif ( WIN32 )
        target_link_libraries(${target_name}
            PRIVATE
                ws2_32
                crypt32
                advapi32
                ole32
                oleaut32
                uuid
                user32
                shell32
        )
    endif()
endfunction()
