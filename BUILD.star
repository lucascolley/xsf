# The tests of tests/CMakeLists.txt, one target for each file:
#
#     bulb test //...
#     bulb test //:scipy_special_tests_test_zeta

cxx_library(
    name = "xsf",
    exported_headers = glob(["include/**/*.h", "include/**/*.hh", "include/**/*.hpp"]),
    header_namespace = "",
    public_include_directories = ["include"],
)

# The reference tables, at the revision pixi.toml has.
XSREF_REV = "537a2bcc0212e248d1a94ae512a81534df29a419"

http_archive(
    name = "xsref",
    urls = ["https://github.com/scipy/xsref/archive/%s.tar.gz" % XSREF_REV],
    sha256 = "f7aa8e6eab019dd7ddff11b9b253bc179742ece602628b79c1b6d3143183d3aa",
    strip_prefix = "xsref-%s/src/xsref" % XSREF_REV,
)

pkg_config(
    name = "catch2",
    modules = ["catch2-with-main"],
    host = ["catch2 >=3"],
)

pkg_config(
    name = "arrow",
    modules = ["arrow", "parquet"],
    host = ["libarrow-all >=22,<23"],    # Arrow 23 requires C++20; the tests are C++17
)

[cxx_test(
    name = src.removeprefix("tests/").removesuffix(".cpp").replace("/", "_"),
    srcs = [src],
    headers = ["tests/testing_utils.h"],
    deps = [":xsf", ":catch2", ":arrow"],
    compiler_flags = ["-std=c++17"],
    # Relative to the directory a test starts in, which holds its `data`.
    preprocessor_flags = ['-DXSREF_TABLES_PATH="xsref/tables"'],
    data = {"xsref": ":xsref"},
) for src in glob(["tests/*/test_*.cpp"])]
