#!/bin/bash -l
#SBATCH --job-name=femuss-gpu
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --time=00:30:00
#SBATCH --partition=standard-g
#SBATCH --hint=nomultithread
#SBATCH --account=project_465003392
#SBATCH --exclusive
#SBATCH --gres=gpu:1

source ../../femusspaths
mpicrayGPU
module load perftools
echo $COMPILER
module list
export current=$PWD
export PAT_RT_TRACE_API=1
export OMP_TARGET_OFFLOAD=MANDATORY

# 1. Clean old results first
rm -rf results trace_profiling_CG_GPU calltree_CG_GPU PFemuss.OMPICRAYGPU+pat+*/ PFemuss.OMPICRAYGPU+pat
mkdir -p results

# 2. Build and instrument
cd ../../Prog+Libs/Femuss/Executables/Unix/
make clean; make release NPROCS=16
pat_build -w -u -g mpi PFemuss.OMPICRAYGPU
cd $current
mv ../../Prog+Libs/Femuss/Executables/Unix/PFemuss.OMPICRAYGPU+pat .

# 3. Run
srun -u -n 1 ./PFemuss.OMPICRAYGPU+pat hackatonCase -postprocessfolder post -restartfolder rst

# 4. Reports, iteration count, cleanup
pat_report -T -o trace_profiling_CG_GPU PFemuss.OMPICRAYGPU+pat+*/
pat_report -O ct -o calltree_CG_GPU PFemuss.OMPICRAYGPU+pat+*/
grep "CG finished" slurm-${SLURM_JOB_ID}.out
rm ./PFemuss.OMPICRAYGPU+pat