#!/bin/bash
set -uo pipefail

INDIRS=("../data/common3d" "../data/hns_shapes")
for INDIR in ${INDIRS[@]}; do
    OUTDIR="${INDIR/#data/output}"
    MESHES=$(ls ${INDIR})

    for MESH in ${MESHES[@]}; do
        OUTMESH="${MESH%.obj}_sphere.obj"
        if [ ! -f "${OUTDIR}/${OUTMESH}" ]; then
            echo "Running for ${MESH}"
            LOGFILE="tmp_${MESH%.obj}.log"
            ./../build/map_to_sphere "${INDIR}/${MESH}" "${OUTDIR}/${OUTMESH}" > ${LOGFILE}
        fi
    done
done
