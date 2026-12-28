#!/bin/bash

# Environments
staging=(staging staging-internal)
staging_us=(staging-us staging-internal-us)
staging_uk=(staging-uk staging-internal-uk)
production=(production production-internal)
production_us=(production-us production-internal-us)
production_uk=(production-uk production-internal-uk)

# All AWS environments (used by natGateways)
# shellcheck disable=SC2034
AWS_ENVIRONMENTS=(staging staging-internal staging-us staging-internal-us staging-uk staging-internal-uk production production-internal production-us production-internal-us production-uk production-internal-uk)

envCheck() {
    local -a arg=("$@")
    local -a environments

    if [[ ${#arg[@]} -eq 0 ]]; then
        environments=(
            "${staging[@]}"
            "${staging_us[@]}"
            "${staging_uk[@]}"
            "${production[@]}"
            "${production_us[@]}"
            "${production_uk[@]}"
        )
    elif [[ ${#arg[@]} -eq 1 ]]; then
        case "${arg[0]}" in
        stg) environments=("${staging[@]}") ;;
        stg-us) environments=("${staging_us[@]}") ;;
        stg-uk) environments=("${staging_uk[@]}") ;;
        prod) environments=("${production[@]}") ;;
        prod-us) environments=("${production_us[@]}") ;;
        prod-uk) environments=("${production_uk[@]}") ;;
        *) environments=("$@") ;;
        esac
    else
        environments=("$@")
    fi

    echo "${environments[@]}"
}
