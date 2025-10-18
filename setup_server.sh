#!/bin/bash

# =============================
# Jupyter Notebook GPU Setup
# =============================

echo "🔧 Updating system packages..."
sudo apt update && sudo apt upgrade -y

echo "💻 Checking for NVIDIA GPU..."
if command -v nvidia-smi &> /dev/null
then
    nvidia-smi
else
    echo "⚠️ NVIDIA GPU driver not found. Please install CUDA drivers before proceeding."
fi

echo "🐍 Installing Miniconda..."
cd /tmp
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O miniconda.sh
bash miniconda.sh -b -p $HOME/miniconda
eval "$($HOME/miniconda/bin/conda shell.bash hook)"

echo "✅ Conda installed successfully!"
conda init bash
source ~/.bashrc

echo "📦 Creating Python environment..."
conda create -y -n jupyter_env python=3.10
conda activate jupyter_env

echo "🧠 Installing Jupyter and common ML packages..."
pip install jupyter notebook numpy pandas matplotlib torch torchvision torchaudio tensorflow

echo "🔐 Setting up Jupyter password..."
read -p "Enter a password for Jupyter: " PASSWORD
HASHED=$(python3 -c "from notebook.auth import passwd; print(passwd('$PASSWORD'))")

# Create config file
mkdir -p ~/.jupyter
CONFIG_FILE=~/.jupyter/jupyter_notebook_config.py

echo "c.NotebookApp.password = u'$HASHED'" > $CONFIG_FILE
echo "c.NotebookApp.ip = '0.0.0.0'" >> $CONFIG_FILE
echo "c.NotebookApp.port = 8888" >> $CONFIG_FILE
echo "c.NotebookApp.open_browser = False" >> $CONFIG_FILE
echo "c.NotebookApp.allow_remote_access = True" >> $CONFIG_FILE
echo "✅ Jupyter configuration created!"

echo "🌐 Allowing Jupyter through firewall..."
sudo ufw allow 8888/tcp

echo "🚀 Starting Jupyter Notebook server..."
nohup jupyter notebook --no-browser --port=8888 --ip=0.0.0.0 &

echo ""
echo "🎉 Jupyter Notebook is running!"
echo "👉 Access it using: http://<your_server_ip>:8888"
echo "   (Use the password you set above)"
echo ""
echo "To stop Jupyter: kill \$(ps aux | grep 'jupyter-notebook' | grep -v grep | awk '{print \$2}')"

