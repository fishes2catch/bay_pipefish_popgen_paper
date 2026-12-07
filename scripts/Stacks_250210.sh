#!/bin/bash

# Stacks populations runs for bay pipefish (Syngnathus leptorhynchus) population genomics
# Currey et al. — Ichthyology & Herpetology
#
# Runs the Stacks populations module in one of three modes:
#
#   initial   No whitelist. Used only to write the PLINK map from which the
#             chromosome 1-22 whitelist is built (see generate_whitelist.sh).
#   separate  Two-population run (Causeway, Valino Island) with the whitelist.
#             Loci must be present in >= 80% of individuals within each
#             population (-r 0.8) and across the study (-R 0.8).
#             6,074 SNPs. Used for FST, PCA, STRUCTURE, kinship, permutation
#             and bootstrap analyses.
#   combined  Both locations collapsed into one population, with the whitelist.
#             Same filters, except -r is omitted. 6,310 SNPs.
#             Used for LD and Ne analyses.
#
# Usage:
#   sbatch scripts/Stacks_250210.sh initial
#   sbatch scripts/Stacks_250210.sh separate
#   sbatch scripts/Stacks_250210.sh combined
#
# Input: gstacks catalog in working directory, filtered population map, whitelist
# See Section 0.1 of bay_pipefish_popgen_analysis.qmd for full pipeline context.

#SBATCH --partition=compute
#SBATCH --account=nereus
#SBATCH --job-name=populations
#SBATCH --output=%x-%j.out
#SBATCH --error=%x-%j.err
#SBATCH --time=0-01:00:00
#SBATCH --nodes=1
#SBATCH --mem=5GB
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=8

ml stacks/2.68

MODE="${1:?Usage: Stacks_250210.sh initial|separate|combined}"

COMMON="-t 8 -R 0.8 --min-maf 0.05 --write-single-snp --plink --structure --vcf"

case "${MODE}" in
    initial)
        populations \
            -P ./ \
            -M 250630_separate_filtered_popmap.txt \
            -O ./Populations_initial \
            -r 0.8 \
            ${COMMON}
        ;;
    separate)
        populations \
            -P ./ \
            -M 250630_separate_filtered_popmap.txt \
            -O ./Populations_separate_250630 \
            --whitelist ./plink_working/wl_chr1-22 \
            -r 0.8 \
            --fstats \
            --smooth \
            ${COMMON}
        ;;
    combined)
        populations \
            -P ./ \
            -M 250630_together_filtered_popmap.txt \
            -O ./Populations_together_250630 \
            --whitelist ./plink_working/wl_chr1-22 \
            ${COMMON}
        ;;
    *)
        echo "Unknown mode: ${MODE} (use initial, separate or combined)" >&2
        exit 1
        ;;
esac
