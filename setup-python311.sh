#!/data/data/com.termux/files/usr/bin/bash

echo "🧠 Setting up Python 3.11.9 Lab — $(date)"
echo ""

# Phase 1: Install Build Tools
pkg update -y
pkg install -y clang fftw libopenblas curl unzip make git

# Inject Swap (optional but recommended)
termux-swap create 2048
termux-swap enable

# Clone Python Source
cd ~
git clone https://github.com/python/cpython.git -b 3.11 --depth=1
cd cpython
./configure --prefix=$HOME/.local/python311
make -j$(nproc)
make install

# Inject pip
curl -O https://bootstrap.pypa.io/get-pip.py
~/.local/python311/bin/python3.11 get-pip.py

# Patch .bashrc
echo 'export PATH="$HOME/.local/python311/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

# Phase 2: Drop Launcher
cat <<EOF > ~/ml-launch.sh
#!/data/data/com.termux/files/usr/bin/bash
echo "🧠 ML Launcher Activated — \$(date)"
df -h /data/data/com.termux/files/usr | awk 'NR==2 {print "💾 Storage: "\$4" free / "\$2" total ("\$5" used)"}'
MEM=\$(grep MemAvailable /proc/meminfo | awk '{print \$2 / 1024}')
echo "🧠 RAM Available: \${MEM} MB"
LOAD=\$(cat /proc/loadavg | awk '{print \$1", "\$2", "\$3}')
echo "⚡ CPU Load (1/5/15): \$LOAD"
echo "🚀 Uptime: \$(uptime -p)"
echo "🎯 Starting ML Task..."
python3.11 -c "print('✅ ML Task Complete — placeholder logic')"
echo "🏁 ML Task Finished — \$(date)"
EOF

chmod +x ~/ml-launch.sh

echo ""
echo "✅ Setup Complete. Run '~/ml-launch.sh' to test your lab."
