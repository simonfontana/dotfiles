# shellcheck shell=bash
# Sourced by the bootstrap and by the scripts in bootstrap.d that need
# something from you, so that their prompts stand out from other output.

# prompt_banner <what it's about> <line of instructions>...
prompt_banner() {
    local bold='' colour='' off='' line
    if [[ -t 1 || -n ${BOOTSTRAP_LOG:-} ]]; then
        bold=$'\e[1m' colour=$'\e[1;30;43m' off=$'\e[0m'
    fi
    printf '\n%s YADM BOOTSTRAP NEEDS YOU: %s %s\n' "$colour" "$1" "$off"
    shift
    for line; do
        printf '%s  %s%s\n' "$bold" "$line" "$off"
    done
    echo
}
