#!/bin/bash
set -uo pipefail

RUNS=10
INDIRS=("../data/common3d" "../data/hns_shapes")

for INDIR in ${INDIRS[@]}; do
    MESHES="$(ls ${INDIR})"

    for MESH in ${MESHES[@]}; do
        BASEMESH="${MESH%.obj}"
        if [ ! -f "./logs/${BASEMESH}_collated.log" ]; then
            echo "Running for mesh:" ${BASEMESH}
            for RUN in $(seq ${RUNS}); do
                echo "run" ${RUN}
                ./../build/map_to_sphere "${INDIR}/${MESH}" "./tmp.obj" > "./logs/raw/run_${BASEMESH}_${RUN}.log"
                if [ -f tmp.obj ]; then
                    rm tmp.obj
                fi
            done

            for i in {1..10}; do
                tail -n5 "./logs/raw/run_${BASEMESH}_$i.log" | sed '$ d' | sed '$ d' | sed 's/\x1b\[[0-9;]*m//g' >> "logs/${BASEMESH}_collated.log"
            done
        fi
    done
done
