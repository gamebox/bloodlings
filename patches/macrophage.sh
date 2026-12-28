#!/bin/sh
#
#   "Nothing in the Body is wasted;
#    everything old is taken apart,
#    and everything taken apart is built again."
#           - the Macrophages, custodians of the Marrow
#
#
# This script regenerates the solution patches from the broken
# exercises and the healed answers:
#
#     ./patches/macrophage.sh N        regenerate the patch for vessel N
#     ./patches/macrophage.sh all      regenerate every patch
#
# (An exercise without an entry in answers/ is left alone: some
# vessels, like 999_the_end, are born whole.)
#
set -e

# We check ourselves before we wreck ourselves.
if [ ! -f patches/macrophage.sh ]
then
    echo "But I must be run from the project root directory."
    exit 1
fi

target="$1"
if [ -z "$target" ]
then
    echo "Whose patch shall I salvage? Give me a vessel number, or 'all'."
    exit 1
fi

mkdir -p patches/patches

one() {
    broken="$1"
    true_name=$(basename "$(dirname "$(dirname "$broken")")")
    patch_name="patches/patches/$true_name.patch"
    answer="answers/$true_name/src/main.blood"

    if [ ! -f "$answer" ]
    then
        echo "No answer for $true_name; leaving its patch alone."
        return
    fi
    echo "Salvaging $true_name..."
    diff -u "$broken" "$answer" > "$patch_name" || true
}

if [ "$target" = "all" ]
then
    for broken in exercises/*/src/main.blood
    do
        one "$broken"
    done
else
    numbered=$(printf "%03d" "$target" 2>/dev/null || echo "$target")
    for broken in exercises/"$numbered"_*/src/main.blood
    do
        one "$broken"
    done
fi

echo "The Marrow recycles everything. Patches are new again."
