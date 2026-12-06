#!/bin/bash
#SBATCH -J pyzfs_333
#SBATCH -o JobOutput_pyzfs_%j.out
#SBATCH -N 1
#SBATCH -n 64
#SBATCH -p i8cpu
#SBATCH --mail-type=none

cd $SLURM_SUBMIT_DIR

# load intel oneapi libraries
module purge
module load oneapi_mpi/2025.2.0 oneapi_mkl/2025.2.0 oneapi_compiler/2025.2.0

# Source conda environment initialization
source /home/k0010/k001044/anaconda3/etc/profile.d/conda.sh
conda activate dft

PYZFS=/home/k0010/k001044/anaconda3/envs/dft/bin/pyzfs

echo "Starting PyZFS calculation (333 supercell)..."
srun -n 64 ${PYZFS} --wfcfmt qeh5 --prefix sic3c --path ./tmp > pyzfs.out 2>&1
echo "Finished!"
