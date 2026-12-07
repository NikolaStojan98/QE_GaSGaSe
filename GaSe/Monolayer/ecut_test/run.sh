#!/bin/bash
# Convergence test of cut-off energy.
# Set a variable ecut from 20 to 80 Ry.
for ecut in 26 30 33 35 40 45 50 55 60 65 70; do
# Make input file for the SCF calculation.
# ecutwfc is assigned by variable ecut.
cat > ecut.$ecut.in << EOF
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
 ecutwfc = ${ecut}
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
15 15 1 0 0 0
EOF
# Run SCF calculation.
mpirun -np 4 pw.x <ecut.$ecut.in> ecut.$ecut.out
# Write cut-off and total energies in calc-ecut.dat.
awk '/!/ {printf"%d %s\n",'$ecut',$5}' ecut.$ecut.out >> calc-ecut.dat
# End of for loop
done
