#!/bin/bash
#SBATCH -J 444_paw_zfs
#SBATCH -o JobOutput_paw_%j.out
#SBATCH -N 16
#SBATCH -n 128
#SBATCH -c 8
#SBATCH -p F16cpu
#SBATCH -t 24:00:00
#SBATCH --mail-type=none

cd $SLURM_SUBMIT_DIR

# Load intel libraries
module purge
module load oneapi_mpi/2025.2.0 oneapi_mkl/2025.2.0 oneapi_compiler/2025.2.0

# Set stack size to unlimited to prevent stack overflow in both QE and PyZFS
ulimit -s unlimited

# Hybrid Parallelization Config (8 OpenMP threads per MPI rank)
export OMP_NUM_THREADS=8
export MKL_NUM_THREADS=8

# Clear old tmp directory to start fresh
echo "Clearing old tmp directory..."
rm -rf ./tmp/

QE_BIN_DIR=/home/k0010/k001044/src/qe-7.5/bin
PW=${QE_BIN_DIR}/pw.x

echo "Starting QE SCF calculation with PAW pseudopotentials..."
srun -N 16 -n 128 --cpus-per-task=8 ${PW} < divacancy_scf_paw.in > divacancy_scf_paw.out 2>&1
echo "SCF calculation completed."

# Activate conda environment for PyZFS
source /home/k0010/k001044/anaconda3/etc/profile.d/conda.sh
conda activate dft
PYZFS=/home/k0010/k001044/anaconda3/envs/dft/bin/pyzfs

echo "Starting PyZFS calculation..."
srun -N 16 -n 128 --cpus-per-task=8 ${PYZFS} --wfcfmt qeh5 --prefix sic3c --path ./tmp > pyzfs.out 2>&1
echo "PyZFS calculation completed."
