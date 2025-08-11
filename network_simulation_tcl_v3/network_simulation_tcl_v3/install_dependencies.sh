#!/bin/bash

# Update system packages
sudo apt update -y

# Install dependencies
sudo apt install -y build-essential autoconf automake libxmu-dev

# Optional: Install gcc-4.8 and g++-4.8 if needed for NS-allinone-2.35
if ! dpkg -s gcc-4.8 g++-4.8 >/dev/null 2>&1; then
  sudo apt install -y gcc-4.8 g++-4.8
fi

# Install NS2
sudo apt install -y ns2 || { echo "NS2 installation failed"; exit 1; }

# Install NAM
if ! sudo apt install -y nam; then
  wget -O nam_1.15-3_amd64.deb http://mirrors.kernel.org/ubuntu/pool/universe/n/nam/nam_1.15-3_amd64.deb
  sudo dpkg -i nam_1.15-3_amd64.deb
  sudo apt install -f -y
fi

# Install XGraph
if ! sudo apt install -y xgraph; then
  wget -O xgraph_12.1-15_amd64.deb http://mirrors.kernel.org/ubuntu/pool/universe/x/xgraph/xgraph_12.1-15_amd64.deb
  sudo dpkg -i xgraph_12.1-15_amd64.deb
  sudo apt install -f -y
fi

# Check installations
echo "Checking installations..."
ns -v && echo "NS2 installed successfully."
nam && echo "NAM installed successfully."
xgraph xgraph.in && echo "XGraph installed successfully." || echo "Error: XGraph may require an X11 graphical session."

echo "Installation process complete!"
