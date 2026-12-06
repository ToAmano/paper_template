#!/bin/bash
#SBATCH -J pyzfs_gamma            # Job name
#SBATCH -o JobOutput_pyzfs_%j.out # Output file name
#SBATCH -N 1                       # 1 node
#SBATCH -n 64                      # 64 MPI tasks
#SBATCH -p i8cpu                   # test node partition
#SBATCH --mail-type=none

cd $SLURM_SUBMIT_DIR

# load intel oneapi libraries
module purge
module load oneapi_mpi/2025.2.0 oneapi_mkl/2025.2.0 oneapi_compiler/2025.2.0

# Source conda environment initialization
source /home/k0010/k001044/anaconda3/etc/profile.d/conda.sh
conda activate dft

PYZFS=/home/k0010/k001044/anaconda3/envs/dft/bin/pyzfs

echo "Starting PyZFS calculation (Gamma-point)..."
srun -n 64 ${PYZFS} --wfcfmt qeh5 --prefix sic3c --path ./tmp > pyzfs.out 2>&1
echo "Finished!"
