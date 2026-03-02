rsync -av --exclude='.git' ~/VeloraOs/installer/ \
    ~/VeloraOs/archiso/configs/baseline/airootfs/root/velora/
sudo rm -rf ~/VeloraOs/output/* ~/VeloraOs/work
sudo mkarchiso -v -o ~/VeloraOs/output/ ~/VeloraOs/archiso/configs/baseline/
