#!/bin/bash

# Quick submission script for array bootstrap analysis
# This script submits the array job and sets up monitoring

echo "========================================="
echo "BOOTSTRAP FST ARRAY ANALYSIS SUBMISSION"
echo "========================================="
echo "This will submit 50 parallel jobs for bootstrap Fst analysis"
echo "Total iterations: 1000 (50 jobs × 20 iterations each)"
echo "Expected runtime: 1-2 hours"
echo ""

# Check if required files exist
if [[ ! -f "array_bootstrap_fst.sh" ]]; then
    echo "ERROR: array_bootstrap_fst.sh not found!"
    echo "Make sure the array job script is in the current directory."
    exit 1
fi

if [[ ! -f "combine_script_clear.sh" ]]; then
    echo "ERROR: combine_script_clear.sh not found!"
    echo "Make sure the combine script is in the current directory."
    exit 1
fi

if [[ ! -f "plink_working/wl_6074snps" ]]; then
    echo "ERROR: Whitelist file not found: plink_working/wl_6074snps"
    echo "Make sure your whitelist file exists."
    exit 1
fi

if [[ ! -f "250630_separate_filtered_popmap.txt" ]]; then
    echo "ERROR: Popmap file not found: 250630_separate_filtered_popmap.txt"
    echo "Make sure your popmap file exists."
    exit 1
fi

echo "All required files found ✓"
echo ""

# Make scripts executable
chmod +x array_bootstrap_fst.sh
chmod +x combine_script_clear.sh

echo "Submitting array job..."
JOB_ID=$(sbatch array_bootstrap_fst.sh | grep -o '[0-9]\+')

if [[ -n "$JOB_ID" ]]; then
    echo "✓ Array job submitted successfully!"
    echo "Job ID: $JOB_ID"
    echo ""
    echo "Monitor progress with:"
    echo "  squeue -u $(whoami)"
    echo "  squeue -j $JOB_ID"
    echo ""
    echo "Check individual array job outputs:"
    echo "  ls fst_bootstrap_array-${JOB_ID}_*.out"
    echo ""
    echo "When all jobs complete, run:"
    echo "  bash combine_script_clear.sh"
    echo ""
    echo "========================================="
    echo "Job submission complete!"
    echo "Check back in 1-2 hours for results."
    echo "========================================="
else
    echo "ERROR: Failed to submit job!"
    exit 1
fi

