#!/usr/bin/env bash

set -e

# shellcheck source=scripts/logger.sh
source "$(dirname "$0")/logger.sh"
# shellcheck source=scripts/utils.sh
source "$(dirname "$0")/utils.sh"

main() (
    error=0
    repo="$1"
    repo_name="$2"
    manifests_dir=$(realpath "$3")
    workflows_dir=$(realpath "$4")
    is_rust="$5"
    target="$6"

    declare -A variants_array
    declare -A appnames_array
    declare -A is_allowed_makefile_array

    if echo "$repo_name" | grep -q "app.*boilerplate"; then
        is_boilerplate=true
    else
        is_boilerplate=false
    fi

    # Parse all manifest files
    if [[ -n "${target}" ]]; then
        manifests_list="${manifests_dir}/manifest_${target}.json"
    else
        manifests_list=$(find "$manifests_dir" -type f -name "*.json")
    fi
    while IFS= read -r manifest; do
        log_info "Checking manifest $manifest"

        # Parse all variants of each manifest to grab all appnames and variants
        variants_list=$(cat "$manifest" | jq ".VARIANTS | keys[]" | sed 's/"//g')
        while IFS= read -r variant; do
            log_info "Checking variant $variant"
            appname="$(jq -r --arg v "$variant" '.VARIANTS[$v].APPNAME' "$manifest")"

            # Store the variant as key of an associative array to auto remove duplicates from variants
            variants_array["$variant"]=1
            appnames_array["$appname"]=1
        done < <(echo "$variants_list")

        is_allowed_makefile=$(jq -r '.IS_ALLOWED_MAKEFILE' "$manifest")
        is_allowed_makefile_array["$manifest"]=$is_allowed_makefile
    done < <(echo "$manifests_list")

    log_info "All manifests checked"

    # Check each appname
    for appname in "${!appnames_array[@]}"; do
        if "$is_boilerplate"; then
            log_success "APPNAME '$appname' is valid for Boilerplate"
        else
            if [[ "$appname" == "boilerplate" || "$appname" == "Boilerplate" ]]; then
                log_error "APPNAME should refer to your application's name, not '$appname'"
                error=1
            else
                log_success "APPNAME name '$appname' is valid"
            fi
        fi
    done

    # Check each variant
    for variant in "${!variants_array[@]}"; do
        if "$is_boilerplate"; then
            log_success "VARIANT name '$variant' is valid for Boilerplate"
        else
            if [[ "$variant" == "BOL" || "$variant" == "boilerplate" || "$variant" == "Boilerplate" ]]; then
                log_error "VARIANT name should refer to your coin ticker, not boilerplate's '$variant'"
                error=1
            else
                log_success "VARIANT name '$variant' is valid"
            fi
        fi
    done

    # check if makefile included in the app makefile is allowed (bypass for rust apps - empty array)
    for manifest in "${!is_allowed_makefile_array[@]}"; do
        if [ "${is_allowed_makefile_array[$manifest]}" == "false" ]; then
            log_error "Makefile $manifest is not standard."
            log_error "Please refer to the Boilerplate app makefile available here : https://github.com/LedgerHQ/app-boilerplate/blob/master/Makefile"
            error=1
        else
            log_success "Makefile $manifest is standard"
        fi
    done

    if grep -qRl --include="*Makefile*" "HAVE_BOLOS_UX" "$repo"; then
        log_error "The Makefile contains an outdated flag 'HAVE_BOLOS_UX'"
        error=1
    fi

    # check if there are no forbidden compilation flags (e.g. debug flags)
    forbidden_flags_file="${workflows_dir}/config/forbidden-flags.json"

    if [[ ${is_rust} == true ]]; then
        echo "$RUSTFLAGS" > env_rustflags.txt
        echo "$CARGO_ENCODED_RUSTFLAGS" > env_cargo_encoded_rustflags.txt

        forbidden_flags=$(jq -r '.forbidden.rust[]' "$forbidden_flags_file")

        while IFS= read -r forbidden_flag; do
            echo "Checking flag $forbidden_flag"
            if grep -Pq "$forbidden_flag" Cargo.toml .cargo/config.toml env_rustflags.txt env_cargo_encoded_rustflags.txt; then
                log_error_no_header "Detected forbidden flag $forbidden_flag in build output."
                error=1
            else
                log_info "Did not find forbidden flag $forbidden_flag in build output."
            fi
        done <<< "$forbidden_flags"
    else
        forbidden_flags=$(jq -r '.forbidden.c[]' "$forbidden_flags_file")

        cd "$repo"
        entrypoint_filepath=$(grep -rP \
            --exclude-dir='deps' \
            --exclude-dir='tests' \
            --exclude-dir='vendor' \
            --include='*.c' \
            '\b(app_)?main\s*\([^)]*\)' . | cut -d':' -f1 | head -n1)
        entrypoint_filepath=${entrypoint_filepath#./}
        entrypoint_filepath=${entrypoint_filepath%.c}.o

        build_dir=$(ledger-manifest -ob ledger_app.toml)
        USE_CMAKE=false
        is_cmake_app ledger_app.toml && USE_CMAKE=true

        if [ -n "${build_dir}" ]; then
            for cur_manifest in $manifests_list; do
                for variant in "${!variants_array[@]}"; do
                    build_target=$(jq -r --arg v "${variant}" '.VARIANTS[$v].TARGET' "${cur_manifest}")
                    eval "BOLOS_SDK=\$$(echo "${build_target/s2/sp}" | tr '[:lower:]' '[:upper:]')_SDK"

                    if [[ "${USE_CMAKE}" == true ]]; then
                        variant_param=$(jq -r '.VARIANT_PARAM' "${cur_manifest}")
                        cmake_dir=$(mktemp -d)
                        log_info "Reading compile commands for ${variant_param}=${variant}. Using $BOLOS_SDK"

                        (cd "${build_dir}" && BOLOS_SDK="${BOLOS_SDK}" cmake --preset "${build_target}" -B "${cmake_dir}" -D"${variant_param}=${variant}" > /dev/null)
                        jq -r '.[] | .command // (.arguments | join(" "))' \
                            "${cmake_dir}/compile_commands.json" > build_dry_run_output.txt
                        rm -rf "${cmake_dir}"

                        if [[ ! -s build_dry_run_output.txt ]]; then
                            log_error_no_header "No compile command found"
                            error=1
                        fi
                    else
                        log_info "Trying to make --dry-run for rule build/${build_target}/obj/app/${entrypoint_filepath}. Using $BOLOS_SDK"

                        make -C "${build_dir}"  \
                            BOLOS_SDK="${BOLOS_SDK}" \
                            TARGET="${build_target}" \
                            --dry-run build/"${build_target}"/obj/app/"${entrypoint_filepath}" 2>&1 | tee build_dry_run_output.txt
                    fi

                    for forbidden_flag in $forbidden_flags; do
                        log_info "Checking for forbidden flag $forbidden_flag"
                        if grep -q "$forbidden_flag" build_dry_run_output.txt; then
                            log_error_no_header "Detected forbidden flag $forbidden_flag in build output."
                            error=1
                        else
                            log_info "Did not find forbidden flag $forbidden_flag in build output."
                        fi
                    done
                done
            done
        else
            log_error_no_header "build directory not found in ledger_app.toml!" >&2
            error=1
        fi
        cd -
    fi

    if [[ error -eq 0 ]]; then
        log_success "The Makefile is compliant"
    else
        log_error_no_header "At least one error has been found"
        log_error_no_header "Please check the Makefile content"
    fi
    return "$error"
)

main "$@"
