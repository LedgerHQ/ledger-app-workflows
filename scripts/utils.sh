#!/usr/bin/env bash
# Sourced helpers

# Same rule as the deployment pipeline
is_cmake_app() {
    local build_dir="$1"
    grep -qE '^[[:space:]]*ledger_app[[:space:]]*\(' "${build_dir}/CMakeLists.txt" 2>/dev/null
}

check_cmake_sdk() {
    local sdk="$1"
    if [[ ! -f "${sdk}/cmake/LedgerApp.cmake" ]]; then
        echo "::error::CMake application, but the SDK has no cmake/LedgerApp.cmake: use 'sdk_reference'"
        return 1
    fi
}

# Sets CMAKE_ARGS, ignoring unknown variants as make does
cmake_flags_to_args() {
    local preset="$1"
    shift
    local variant_param variant_values flag

    cmake --preset "${preset}" > /dev/null || return 1
    read -r _ variant_param variant_values < <(cmake --build --preset "${preset}" --target listvariants | grep '^VARIANTS ') || {
        echo "::error::No variants listed by the '${preset}' preset"
        return 1
    }

    CMAKE_ARGS=()
    for flag in "$@"; do
        if [[ "${flag%%=*}" == "${variant_param}" && " ${variant_values} " != *" ${flag#*=} "* ]]; then
            echo "::notice::'${flag}' is not a variant of this application (${variant_values}), building the default one"
            continue
        fi
        CMAKE_ARGS+=("-D${flag}")
    done
}
