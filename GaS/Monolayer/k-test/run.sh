#!/bin/bash
# Convergence test of k-points grid.
# Set a variable k-point from 4 to 14.
for k in 4 6 8 10 11 12 13 14 15 16; do
# Make input file for the SCF calculation.
# k-points grid is assigned by variable n.
cat > kpoint.$k.in << EOF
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
 ecutwfc=45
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
${k} ${k} 1 0 0 0
EOF
# Run pw.x for SCF calculation.
mpirun -np 4 pw.x <kpoint.$k.in>kpoint.$k.out
# Write the number of k-points (= k*k*1) and
# the total energy in calc-kpoint.dat
awk '/!/ {printf"%d %s\n",'$k*$k',$5}' kpoint.$k.out >> calc-kpoint.dat
# End of for loop.
done
