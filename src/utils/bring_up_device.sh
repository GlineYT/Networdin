sudo ip tuntap add dev tap0 mode tap
sudo ip link set tap0 address fa:46:ee:98:c4:be   # explicit MAC
sudo ip addr add 10.0.0.1/24 dev tap0 #Hardcoded IP. Change if needed
sudo ip link set tap0 up
