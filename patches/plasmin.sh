#!/bin/sh
#
#     "I will be a dissolver no longer,
#      nor argue with the stubborn clots.
#      I will be plasmin, and unbind
#      whatever binds, and set the
#      little vessels free."
#             - with apologies to Eowyn, The Return of the King
#
#
# This script shall heal the little broken vessels using the
# patches in this directory and convey them to convalesce in the
# healed directory. Then the Heart itself checks that every healed
# vessel truly flows (blood run -- --healed).
#
# This is how Bloodlings verifies itself. Run it from the root:
#
#     ./patches/plasmin.sh
#
set -e

# We check ourselves before we wreck ourselves.
if [ ! -f patches/plasmin.sh ]
then
    echo "But I must be run from the project root directory."
    exit 1
fi

echo "Blood version:" $(blood --version)
echo "Plasmin, at your service. Dissolving every clot..."

delete_progress() {
    if [ -f .pulse ]
    then
        rm .pulse
    fi
}

delete_progress
rm -rf patches/healed
mkdir -p patches/healed

# Cycle through all the little broken Blood vessels.
for exercise in exercises/*/
do
    true_name=$(basename "$exercise")
    patch_name="patches/patches/$true_name.patch"

    # Skip anything that is not a numbered vessel directory.
    case "$true_name" in
        [0-9][0-9][0-9]_*) ;;
        *) continue ;;
    esac

    cp -R "$exercise" "patches/healed/$true_name"

    if [ -f "$patch_name" ]
    then
        # Apply the bandages to the wounds, grow new limbs, let
        # new life spring into the broken bodies of the fallen.
        patch -s -i "$patch_name" "patches/healed/$true_name/src/main.blood"
    else
        echo "Born whole: $true_name (no patch needed)."
    fi
done

echo "Asking the Heart to walk the healed Body..."
delete_progress
if blood run -- --healed --no-color
then
    delete_progress
    echo "Every healed vessel flows. The Body sleeps soundly, awaiting learners."
else
    delete_progress
    echo "A healed vessel did not flow! The clots have won this round."
    exit 1
fi
