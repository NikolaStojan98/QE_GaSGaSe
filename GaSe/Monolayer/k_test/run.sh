#!/bin/bash
# Convergence test of k-points grid.
# Set a variable k-point from 4 to 14.
for k in 4 6; do
# Make input file for the SCF calculation.
# k-points grid is assigned by variable n.
cat > kpoint.$k.in << EOF
&CONTROL
 calculation='scf'
 prefix='GaSe_mono'
 outdir='./out_tmp'
 pseudo_dir='../pseudo'
 forc_conv_thr=7.8d-4 ! 0.02 eV/A
 etot_conv_thr=7.3d-6 ! 1e-4 eV
 tprnfor=.true.
 tstress=.true.
/
&SYSTEM
 ibrav=0
 nat=4
 ntyp=2
 ecutwfc = 40
 ecutrho= 350
 occupations='smearing'
 smearing='gaussian'
 degauss=0.001
/
&ELECTRONS
 conv_thr=1.0d-8
 mixing_beta=0.5
/
ATOMIC_SPECIES
Ga 69.723 Ga.pbe-dn-kjpaw_psl.1.0.0.upf
Se 78.971 Se.pbe-dn-kjpaw_psl.1.0.0.upf
CELL_PARAMETERS angstrom
      3.7734367300       0.0000000000       0.0000000000
     -1.8867183650       3.2678920678       0.0000000000
      0.0000000000       0.0000000000      22.0000000000
ATOMIC_POSITIONS crystal
  Se   0.3333333300   0.6666666700   0.3919937500
  Ga   0.6666666700   0.3333333300   0.4445283100
  Ga   0.6666666700   0.3333333300   0.5554716900
  Se   0.3333333300   0.6666666700   0.6080062500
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
