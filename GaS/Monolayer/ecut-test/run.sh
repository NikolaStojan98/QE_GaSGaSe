#!/bin/bash
# Convergence test of cut-off energy.
# Set a variable ecut from 20 to 80 Ry.
for ecut in 26 30 33 35 40 45 50 55 60 65 70; do
# Make input file for the SCF calculation.
# ecutwfc is assigned by variable ecut.
cat > ecut.$ecut.in << EOF
&CONTROL
 calculation='scf'
 prefix='GaS_mono'
 outdir='./out'
 pseudo_dir='../pseudo'
 forc_conv_thr = 5.0d-4    
 etot_conv_thr = 1.0d-5    
 tprnfor=.true.
 tstress=.true.
/
&SYSTEM
 ibrav=0
 nat=4
 ntyp=2
 ecutwfc=${ecut}
 ecutrho=300
 occupations='smearing'
 smearing='gaussian'
 degauss=0.001
/
&ELECTRONS
 conv_thr=1.0d-9
 mixing_beta=0.5
/
ATOMIC_SPECIES
Ga 69.723 Ga.pbe-dn-kjpaw_psl.1.0.0.UPF
S 32.06 S.pbe-n-kjpaw_psl.1.0.0.UPF
CELL_PARAMETERS angstrom
 3.5932500000  0.0000000000  0.0000000000
-1.7966250000  3.1118457821  0.0000000000
 0.0000000000  0.0000000000 22.585009
ATOMIC_POSITIONS crystal
S  0.6666666667 0.3333333333 0.3984944241
Ga 0.3333333333 0.6666666667 0.4457904207
Ga 0.3333333333 0.6666666667 0.5542095793
S  0.6666666667 0.3333333333 0.6015055759
K_POINTS automatic
15 15 1 0 0 0
EOF
# Run SCF calculation.
mpirun -np 4 pw.x <ecut.$ecut.in> ecut.$ecut.out
# Write cut-off and total energies in calc-ecut.dat.
awk '/!/ {printf"%d %s\n",'$ecut',$5}' ecut.$ecut.out >> calc-ecut.dat
# End of for loop
done
