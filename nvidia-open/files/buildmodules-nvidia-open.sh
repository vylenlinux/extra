#!/bin/sh

# dkms scripts for nvidia-open
dkms_install() {
    # shellcheck disable=SC2045
    kernel_version="$(find /usr/lib/modules -maxdepth 1 -type d -iname '*-linux' -printf "%f\n" | sort -V | tail -n1)"

    [ -n "${kernel_version}" ] || kernel_version="$(uname -r)"
    printf "dkms: building nvidia modules for kernel %s...\n" "${kernel_version}"

    dkms add     -m nvidia/%version%
    dkms build   -m nvidia/%version% -k "${kernel_version}"
    dkms install -m nvidia/%version% -k "${kernel_version}"
}

dkms_remove() {
    for dir in /var/lib/dkms/nvidia/[0-9]*; do
        [ -d "$dir" ] || continue

        version="${dir##*/}"
        printf 'dkms: removing nvidia/%s...\n' "${version}"

        [ -e "${dir}/source" ] || {
            printf "dkms: broken entry, deleting %s\n" "${dir}"
            rm -rf -- "${dir}"

            continue
        }

        dkms remove -m "nvidia/${version}" --all || {
            printf "dkms: removal failed, deleting stale entry %s\n" "${dir}"
            rm -rf -- "${dir}"
        }
    done

    rmdir /var/lib/dkms/nvidia 2>/dev/null || :
}

case "${1}" in
    install) dkms_install ;;
    remove) dkms_remove ;;

    *)
        dkms_remove
        dkms_install
    ;;
esac
