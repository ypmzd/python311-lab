#!/data/data/com.termux/files/usr/bin/bash

echo "🧠 Setting up Python 3.11.9 Lab — $(date)"
echo ""

# Phase 1: Install Build Tools
pkg update -y
pkg install -y clang fftw libopenblas curl unzip make git

# Phase 2: Swap Injection (only if not active)
if ! termux-swap status | grep -q "enabled"; then
  echo "💾 Injecting swap..."
  termux-swap create 2048
  termux-swap enable
else
  echo "💾 Swap already enabled."
fi

# Phase 3: Environment Flags
cat <<EOF > ~/env.sh
export CFLAGS="-O2 -fPIC"
export LDFLAGS="-lopenblas"
export NPY_BLAS_ORDER="openblas"
export NPY_LAPACK_ORDER="openblas"
EOF

if ! grep -q "source ~/env.sh" ~/.bashrc; then
  echo 'source ~/env.sh' >> ~/.bashrc
fi
source ~/env.sh

# Phase 4: Python Build
cd ~
if [ ! -d "cpython" ]; then
  git clone https://github.com/python/cpython.git -b 3.11 --depth=1
fi
cd cpython
./configure --prefix=$HOME/.local/python311
make -j$(nproc)
make install

# Phase 5: pip Injection
curl -O https://bootstrap.pypa.io/get-pip.py
~/.local/python311/bin/python3.11 get-pip.py

# Phase 6: Shell Patch
if ! grep -q "$HOME/.local/python311/bin" ~/.bashrc; then
  echo 'export PATH="$HOME/.local/python311/bin:$PATH"' >> ~/.bashrc
fi
source ~/.bashrc

# Phase 7: ML Launcher Drop
cat <<EOF > ~/ml-launch.sh
#!/data/data/com.termux/files/usr/bin/bash
echo "🧠 ML Launcher Activated — \$(date)"
echo ""
echo "📊 System Resources:"
df -h /data/data/com.termux/files/usr | awk 'NR==2 {print "💾 Storage: "\$4" free / "\$2" total ("\$5" used)"}'
MEM=\$(grep MemAvailable /proc/meminfo | awk '{print \$2 / 1024}')
echo "🧠 RAM Available: \${MEM} MB"
LOAD=\$(uptime | awk -F'load average:' '{print \$2}' | sed 's/^ //')
echo "⚡ CPU Load (1/5/15): \$LOAD"
echo ""
echo "🚀 Uptime: \$(uptime -p)"
echo ""
echo "🎯 Starting ML Task..."
python3.11 -c "print('✅ ML Task Complete — placeholder logic')"
echo "🏁 ML Task Finished — \$(date)"
EOF

chmod +x ~/ml-launch.sh

echo ""
echo "✅ Setup Complete. Run '~/ml-launch.sh' to test your lab."
