#!/bin/bash
#SBATCH -J pyzfs_444
#SBATCH -o JobOutput_pyzfs_%j.out
#SBATCH -N 16
#SBATCH -n 128
#SBATCH -c 8
#SBATCH -p F16cpu
#SBATCH -t 24:00:00
#SBATCH --mail-type=none

cd $SLURM_SUBMIT_DIR

# load intel oneapi libraries
module purge
module load oneapi_mpi/2025.2.0 oneapi_mkl/2025.2.0 oneapi_compiler/2025.2.0

# Set stack size to unlimited to prevent stack overflow
ulimit -s unlimited

export OMP_NUM_THREADS=8
export MKL_NUM_THREADS=8

# Source conda environment initialization
source /home/k0010/k001044/anaconda3/etc/profile.d/conda.sh
conda activate dft

PYZFS=/home/k0010/k001044/anaconda3/envs/dft/bin/pyzfs

# Backup previous stdout to avoid losing history
if [ -f "pyzfs.out" ]; then
  mv pyzfs.out pyzfs.out.bak_$(date +%Y%m%d_%H%M%S)
fi

echo "Starting PyZFS calculation (444 supercell)..."
srun -N 16 -n 128 --cpus-per-task=8 ${PYZFS} --wfcfmt qeh5 --prefix sic3c --path ./tmp > pyzfs.out 2>&1
echo "Finished!"
