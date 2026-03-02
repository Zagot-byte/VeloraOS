#!/bin/bash
# Sync installer into airootfs then build
rsync -av ~/VeloraOs/installer/ \
    ~/VeloraOs/archiso/configs/baseline/airootfs/root/installer/
sudo rm -rf ~/VeloraOs/output/* ~/VeloraOs/work
sudo mkarchiso -v -o ~/VeloraOs/output/ \
    ~/VeloraOs/archiso/configs/baseline/airootfs/root/installer/
