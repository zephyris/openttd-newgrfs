#!/usr/bin/env bash
# Incremental build script for Square Sausage - Scottish Townset
# 1. Finds all *.yaml under buildings/, construction/, and fences/, re-rendering with
#    pixelbuilding only if any expected output PNG is missing or older than its YAML.
# 2. Post-processes superstore brand sign PNGs under buildings/superstore/brands/
#    with pixelbuilding.postproc + pixelbuilding.dither if missing or out of date.
# 3. Preprocesses the PNML and compiles square-sausage_scottish-townset.grf with nmlc.
#
# Usage:
#   ./build.sh [--force] [copy_dest_dir]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FORCE=0
COPY_DEST=""

for arg in "$@"; do
    case "$arg" in
        --force|-f)
            FORCE=1
            ;;
        *)
            COPY_DEST="$arg"
            ;;
    esac
done

# Pick python executable that has pixelbuilding installed (Linux, macOS, Git Bash, and WSL)
PYTHON=""
for candidate in python3 python python.exe; do
    if command -v "$candidate" >/dev/null 2>&1 && "$candidate" -c "import pixelbuilding" >/dev/null 2>&1; then
        PYTHON="$candidate"
        break
    fi
done
if [ -z "$PYTHON" ]; then
    if command -v python3 >/dev/null 2>&1; then
        PYTHON="python3"
    else
        PYTHON="python"
    fi
fi

get_output_prefix() {
    local yaml="$1"
    local prefix
    prefix=$(sed -nE 's/^[[:space:]]*output_prefix:[[:space:]]*"?([^"#[:space:]]+)"?.*/\1/p' "$yaml" | head -n 1 | tr -d '\r')
    if [ -z "$prefix" ]; then
        prefix="$(basename "$yaml" .yaml)"
    fi
    printf '%s' "$prefix"
}

rebuild_if_needed() {
    local yaml="$1"
    local include_ground="$2"
    local dir prefix needs_build
    dir="$(dirname "$yaml")"
    prefix="$(get_output_prefix "$yaml")"
    needs_build="$FORCE"

    local suffixes=(
        "_8bpp.1x.png"
        "_8bpp.4x.png"
        "_snow_8bpp.1x.png"
        "_snow_8bpp.4x.png"
    )
    if [ "$include_ground" = "true" ]; then
        suffixes+=(
            "_ground_8bpp.1x.png"
            "_ground_8bpp.4x.png"
            "_ground_snow_8bpp.1x.png"
            "_ground_snow_8bpp.4x.png"
        )
    fi

    if [ "$needs_build" -eq 0 ]; then
        for sfx in "${suffixes[@]}"; do
            local png="${dir}/${prefix}${sfx}"
            if [ ! -f "$png" ] || [ "$yaml" -nt "$png" ]; then
                needs_build=1
                break
            fi
        done
    fi

    if [ "$needs_build" -eq 1 ]; then
        echo "Rendering: $yaml"
        if [ "$include_ground" = "true" ]; then
            "$PYTHON" -m pixelbuilding "$yaml" < /dev/null
        else
            "$PYTHON" -m pixelbuilding "$yaml" --ground false < /dev/null
        fi
    fi
}

rebuild_superstore_brands() {
    local src_dir="buildings/modern/superstore/brands"
    local out_dir="buildings/modern/superstore"
    local tmp_dir=""

    for scale in 1 4; do
        local shaded="${src_dir}/superstore_brands_shaded.${scale}x.png"
        local material="${src_dir}/superstore_brands_material.${scale}x.png"
        local normal="${src_dir}/superstore_brands_normal.${scale}x.png"
        local texture="${src_dir}/superstore_brands_texture.${scale}x.png"
        local out_png="${out_dir}/superstore_brands_8bpp.${scale}x.png"
        local needs_build="$FORCE"

        if [ "$needs_build" -eq 0 ]; then
            if [ ! -f "$out_png" ] \
                || [ "$shaded" -nt "$out_png" ] \
                || [ "$material" -nt "$out_png" ] \
                || [ "$normal" -nt "$out_png" ] \
                || [ "$texture" -nt "$out_png" ]; then
                needs_build=1
            fi
        fi

        if [ "$needs_build" -eq 1 ]; then
            if [ -z "$tmp_dir" ]; then
                tmp_dir="${out_dir}/.tmp_brands"
                mkdir -p "$tmp_dir"
            fi
            echo "Post-processing superstore brand signs (${scale}x)..."
            local tmp_32="${tmp_dir}/superstore_brands_32bpp.${scale}x.png"
            local tmp_pm="${tmp_dir}/superstore_brands_palmask.${scale}x.png"
            "$PYTHON" -m pixelbuilding.postproc \
                "$shaded" "$material" "$normal" \
                --texture-map "$texture" \
                --scale "$scale" \
                --palmask-out "$tmp_pm" \
                -o "$tmp_32"
            "$PYTHON" -m pixelbuilding.dither \
                "$tmp_32" \
                --palmask "$tmp_pm" \
                -o "$out_png"
        fi
    done

    if [ -n "$tmp_dir" ] && [ -d "$tmp_dir" ]; then
        rm -rf "$tmp_dir"
    fi
}

cd "$SCRIPT_DIR"

echo "Checking building YAMLs..."
while IFS= read -r -d '' yaml; do
    rebuild_if_needed "$yaml" "true"
done < <(find buildings -type f -name '*.yaml' -print0 | sort -z)

echo "Checking construction YAMLs..."
while IFS= read -r -d '' yaml; do
    rebuild_if_needed "$yaml" "true"
done < <(find construction -type f -name '*.yaml' -print0 | sort -z)

echo "Checking fence YAMLs..."
while IFS= read -r -d '' yaml; do
    rebuild_if_needed "$yaml" "false"
done < <(find fences -type f -name '*.yaml' -print0 | sort -z)

if [ -d foundations ]; then
    echo "Checking foundation overlay YAMLs..."
    while IFS= read -r -d '' yaml; do
        dir="$(dirname "$yaml")"
        prefix="$(get_output_prefix "$yaml")"
        needs_build="$FORCE"
        if [ "$needs_build" -eq 0 ]; then
            for sfx in "_8bpp.1x.png" "_8bpp.4x.png" "_snow_8bpp.1x.png" "_snow_8bpp.4x.png"; do
                png="${dir}/${prefix}${sfx}"
                if [ ! -f "$png" ] || [ "$yaml" -nt "$png" ]; then
                    needs_build=1
                    break
                fi
            done
        fi
        if [ "$needs_build" -eq 1 ]; then
            echo "Rendering foundation overlay: $yaml"
            "$PYTHON" -m pixelbuilding "$yaml" --ground false --slopes simple --sprite-margin 32 --foundation-holdout true < /dev/null
        fi
    done < <(find foundations -type f -name '*.yaml' -print0 | sort -z)
fi

echo "Checking superstore brand signs..."
rebuild_superstore_brands

echo "Preprocessing and compiling NewGRF..."
cd "$SCRIPT_DIR/newgrf"
"$PYTHON" "../scripts/nml_preprocessor.py" square-sausage_scottish-townset ez
mv -f square-sausage_scottish-townset_8ez.nml square-sausage_scottish-townset.nml

if command -v nmlc >/dev/null 2>&1; then
    nmlc square-sausage_scottish-townset.nml -c -l lang/square-sausage_scottish-townset
else
    "$PYTHON" -m nml.main square-sausage_scottish-townset.nml -c -l lang/square-sausage_scottish-townset
fi

if [ -n "$COPY_DEST" ]; then
    cp -f square-sausage_scottish-townset.grf "$COPY_DEST"
    echo "Copied GRF to $COPY_DEST"
fi

echo "Done: newgrf/square-sausage_scottish-townset.grf"
