if(CMAKE_CXX_COMPILER_ID STREQUAL "MSVC")
  # Enable the conforming lambda processor, which is not the default in C++17.
  add_compile_options(/Zc:lambda)
endif()

if(CMAKE_BUILD_TYPE STREQUAL "Debug")
  # Enable debug assertions to make sure they won't get triggered in debug builds of
  # downstream code.
    if(MSVC OR (CMAKE_CXX_COMPILER_ID MATCHES "Clang" AND CMAKE_CXX_SIMULATE_ID MATCHES "MSVC"))
        add_compile_definitions(_ITERATOR_DEBUG_LEVEL=2)
    elseif(CMAKE_CXX_COMPILER_ID MATCHES "GNU")
        add_compile_definitions(_GLIBCXX_ASSERTIONS)
    elseif(CMAKE_CXX_COMPILER_ID MATCHES "Clang")
        add_compile_definitions(_LIBCPP_HARDENING_MODE=_LIBCPP_HARDENING_MODE_DEBUG)
    endif()
endif()

set(TEST_BASE_DIR "${CMAKE_SOURCE_DIR}/tests")

include(${CMAKE_SOURCE_DIR}/tests/Coverage.cmake)

include(Catch)
catch_discover_tests(${target_name} ADD_TAGS_AS_LABELS)

# catch_discover_tests(... ADD_TAGS_AS_LABELS) discovers tests by running each
# just-built executable and writes per-target "<target>-<hash>_tests.cmake" files
# with the resulting set_tests_properties(... LABELS ...) calls, but only wires
# them into the build tree's CTestTestfile.cmake, not the installed one above.
# Once all targets are built, pull the LABELS back out of those generated files
# and attach them to the corresponding installed test.
install(CODE "
  set(BUILD_DIR \"${CMAKE_CURRENT_BINARY_DIR}\")
  set(INSTALLED_CTEST_FILE \"${INSTALLED_CTEST_FILE}\")
  set(ALL_TEST_TARGETS \"${ALL_TEST_TARGETS}\")
  include(\"${TEST_BASE_DIR}/InstallCatchLabels.cmake\")
")
