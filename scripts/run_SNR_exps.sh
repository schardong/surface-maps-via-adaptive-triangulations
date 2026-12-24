#!/bin/bash
set -uo pipefail

INDIRS=("../data/common3d" "../data/hns_shapes")
for INDIR in ${INDIRS[@]}; do
    OUTDIR="${INDIR/data\//output/}"
    MESHES=$(ls ${INDIR})

    for MESH in ${MESHES[@]}; do
        case "${MESH}" in
            *.ply) EXT=".ply" ;;
            *.obj) EXT=".obj" ;;
            *)
                echo "error: unsupported extension: ${MESH}" >&2
                continue
                ;;
        esac

        BASEMESH="${MESH%"$EXT"}"
        OUTMESH="${BASEMESH}_sphere${EXT}"

        if [ ! -f "${OUTDIR}/${OUTMESH}" ]; then
            echo "Running for ${MESH}"
            LOGFILE="tmp_${BASEMESH}.log"
            ./../build/map_to_sphere "${INDIR}/${MESH}" "${OUTDIR}/${OUTMESH}" > ${LOGFILE}
        fi
    done
done
