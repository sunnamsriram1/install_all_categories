#!/data/data/com.termux/files/usr/bin/bash
# install_all_termux_tools.sh
# Installs a broad set of pentest / recon tools on Termux (best-effort).
# Run: chmod +x install_all_termux_tools.sh && ./install_all_termux_tools.sh
# IMPORTANT: ensure you have enough storage (run `df -h`) before starting.

set -euo pipefail
LOG="$HOME/tools/install_tools.log"
mkdir -p "$HOME/tools" "$HOME/tools/wordlists" || true
echo "Install started: $(date)" | tee -a "$LOG"

echo -e "\n==> 1) Update packages" | tee -a "$LOG"
pkg update -y && pkg upgrade -y | tee -a "$LOG"

echo -e "\n==> 2) Install base dev packages" | tee -a "$LOG"
pkg install -y git wget curl python python-pip ruby nodejs perl clang make autoconf automake pkg-config \
    openssh unzip zip termux-tools proot-distro golang cmake libxml2 libxslt liblzma \
    libffi libgcrypt libsqlite zlib openssl aria2 tar gpg > >(tee -a "$LOG") 2>&1 || true

# Ensure pip up to date
python -m pip install --upgrade pip setuptools wheel  > >(tee -a "$LOG") 2>&1 || true

echo -e "\n==> 3) Download SecLists (wordlists) for gobuster/dirb/etc" | tee -a "$LOG"
if [ ! -d "$HOME/tools/wordlists/SecLists" ]; then
    git clone --depth 1 https://github.com/danielmiessler/SecLists.git "$HOME/tools/wordlists/SecLists" 2>&1 | tee -a "$LOG" || true
else
    echo "SecLists already present." | tee -a "$LOG"
fi

# -------------------------
# Information_Gathering
# -------------------------
echo -e "\n==> 4) INFORMATION_GATHERING tools" | tee -a "$LOG"

# Nmap
echo -e "\n-- Installing nmap" | tee -a "$LOG"
pkg install -y nmap 2>&1 | tee -a "$LOG" || echo "nmap install failed" | tee -a "$LOG"

# Nikto
echo -e "\n-- Installing nikto (perl script)" | tee -a "$LOG"
if [ ! -d "$HOME/tools/nikto" ]; then
    git clone https://github.com/sullo/nikto.git "$HOME/tools/nikto" 2>&1 | tee -a "$LOG" || true
else
    echo "nikto already cloned." | tee -a "$LOG"
fi

# Gobuster (build from source using Go)
echo -e "\n-- Installing gobuster (Go build)" | tee -a "$LOG"
pkg install -y golang 2>&1 | tee -a "$LOG" || true
export GOPATH="$HOME/go"
export PATH="$PATH:$GOPATH/bin:$HOME/.local/bin"
mkdir -p "$GOPATH" "$GOPATH/src" "$HOME/.local/bin"
if [ ! -d "$HOME/tools/gobuster" ]; then
    git clone https://github.com/OJ/gobuster.git "$HOME/tools/gobuster" 2>&1 | tee -a "$LOG" || true
    cd "$HOME/tools/gobuster" || true
    go build -v ./... 2>&1 | tee -a "$LOG" || echo "gobuster build may have failed on this arch" | tee -a "$LOG"
    # copy binary if exists
    if [ -f ./gobuster ]; then
        cp ./gobuster "$HOME/.local/bin/gobuster"
        chmod +x "$HOME/.local/bin/gobuster"
    fi
fi

# WhatWeb (if not already)
echo -e "\n-- Installing WhatWeb (git clone)" | tee -a "$LOG"
if [ ! -d "$HOME/tools/WhatWeb" ]; then
    git clone https://github.com/urbanadventurer/WhatWeb.git "$HOME/tools/WhatWeb" 2>&1 | tee -a "$LOG" || true
fi

# theHarvester (pip)
echo -e "\n-- Installing theHarvester (pip)" | tee -a "$LOG"
pip install --user theHarvester 2>&1 | tee -a "$LOG" || echo "theHarvester pip install failed" | tee -a "$LOG"

# sublist3r (pip)
echo -e "\n-- Installing sublist3r (pip)" | tee -a "$LOG"
pip install --user sublist3r 2>&1 | tee -a "$LOG" || echo "sublist3r pip install failed" | tee -a "$LOG"

# Port_Scanner_15.py (user's custom script) -- assume present in tools
echo -e "\n-- Note: Port_Scanner_15.py should be placed in ~/tools and is not auto-installed." | tee -a "$LOG"

# -------------------------
# Vulnerability_Analysis
# -------------------------
echo -e "\n==> 5) VULNERABILITY_ANALYSIS tools" | tee -a "$LOG"

# Nikto already cloned above
# sqlmap
echo -e "\n-- Installing sqlmap (git clone)" | tee -a "$LOG"
if [ ! -d "$HOME/tools/sqlmap" ]; then
    git clone --depth 1 https://github.com/sqlmapproject/sqlmap.git "$HOME/tools/sqlmap" 2>&1 | tee -a "$LOG" || true
fi

# wpscan (clone & bundle install)
echo -e "\n-- Installing WPScan (git clone & bundle)" | tee -a "$LOG"
pkg install -y ruby ruby-dev libcurl libxml2 libxslt 2>&1 | tee -a "$LOG" || true
if [ ! -d "$HOME/tools/wpscan" ]; then
    git clone https://github.com/wpscanteam/wpscan.git "$HOME/tools/wpscan" 2>&1 | tee -a "$LOG" || true
    cd "$HOME/tools/wpscan" || true
    gem install bundler 2>&1 | tee -a "$LOG" || true
    # Try bundle install; may need native gems and more space
    if [ -f Gemfile ]; then
        bundle install --path vendor/bundle 2>&1 | tee -a "$LOG" || echo "bundle install may have failed; check logs." | tee -a "$LOG"
    fi
fi

# -------------------------
# Web_Application_Analysis (GUI heavy)
# -------------------------
echo -e "\n==> 6) WEB APPLICATION ANALYSIS tools (GUI-heavy — suggestions)" | tee -a "$LOG"
echo "Burp / w3af / ZAP are GUI or heavy. Recommended: run inside proot-distro (Ubuntu) or on PC." | tee -a "$LOG"

# But install w3af if possible via git (may require many deps)
if [ ! -d "$HOME/tools/w3af" ]; then
    git clone https://github.com/andresriancho/w3af.git "$HOME/tools/w3af" 2>&1 | tee -a "$LOG" || true
    echo "w3af cloned; run inside proot-distro for reliability." | tee -a "$LOG"
fi

# -------------------------
# Database_Assessment
# -------------------------
echo -e "\n==> 7) DATABASE_ASSESSMENT tools" | tee -a "$LOG"
# sqlmap already cloned
# jsql (JSQL Injection - java tool)
if [ ! -d "$HOME/tools/jsql-injection" ]; then
    git clone https://github.com/ron190/jsql-injection.git "$HOME/tools/jsql-injection" 2>&1 | tee -a "$LOG" || true
fi

# -------------------------
# Password_Attacks (hydra, john, hashcat)
# -------------------------
echo -e "\n==> 8) PASSWORD_ATTACKS tools" | tee -a "$LOG"

# Hydra (build)
echo -e "\n-- Installing THC-Hydra (build from source)" | tee -a "$LOG"
pkg install -y openssl-dev libssh libidn libidn-dev 2>&1 | tee -a "$LOG" || true
if [ ! -d "$HOME/tools/thc-hydra" ]; then
    git clone https://github.com/vanhauser-thc/thc-hydra.git "$HOME/tools/thc-hydra" 2>&1 | tee -a "$LOG" || true
    cd "$HOME/tools/thc-hydra" || true
    ./configure --prefix=$HOME/.local 2>&1 | tee -a "$LOG" || echo "configure may fail; check output" | tee -a "$LOG"
    make -j2 2>&1 | tee -a "$LOG" || echo "hydra make may have failed" | tee -a "$LOG"
    make install || true
fi

# John the Ripper (jumbo)
echo -e "\n-- Installing John the Ripper (jumbo)" | tee -a "$LOG"
if [ ! -d "$HOME/tools/john" ]; then
    git clone https://github.com/openwall/john -b bleeding-jumbo "$HOME/tools/john" 2>&1 | tee -a "$LOG" || true
    cd "$HOME/tools/john/src" || true
    ./configure 2>&1 | tee -a "$LOG" || true
    make -sj2 2>&1 | tee -a "$LOG" || echo "john build may fail on mobile" | tee -a "$LOG"
fi

# Hashcat (note: GPU acceleration not available on most phones)
echo -e "\n-- Installing Hashcat (may be limited on mobile)" | tee -a "$LOG"
if [ ! -d "$HOME/tools/hashcat" ]; then
    git clone https://github.com/hashcat/hashcat.git "$HOME/tools/hashcat" 2>&1 | tee -a "$LOG" || true
    cd "$HOME/tools/hashcat" || true
    make -j2 2>&1 | tee -a "$LOG" || echo "hashcat build likely to fail or be slow on ARM." | tee -a "$LOG"
fi
echo "Hashcat: GPU acceleration usually not available on Android; CPU-only runs are slow." | tee -a "$LOG"

# -------------------------
# Wireless_Attacks
# -------------------------
echo -e "\n==> 9) WIRELESS_ATTACKS tools" | tee -a "$LOG"
pkg install -y aircrack-ng reaver wash 2>&1 | tee -a "$LOG" || echo "wireless package install may vary by device" | tee -a "$LOG"
echo "Note: Wireless attacks often require monitor-mode support and root; many Android devices don't support it." | tee -a "$LOG"

# -------------------------
# Reverse_Engineering
# -------------------------
echo -e "\n==> 10) REVERSE_ENGINEERING tools" | tee -a "$LOG"
pkg install -y radare2 apktool 2>&1 | tee -a "$LOG" || true
pkg install -y gdb 2>&1 | tee -a "$LOG" || true
echo "apktool & radare2 installed. For heavy reversing consider a full Linux VM." | tee -a "$LOG"

# -------------------------
# Exploitation_Tools
# -------------------------
echo -e "\n==> 11) EXPLOITATION tools" | tee -a "$LOG"
echo "Metasploit is heavy — recommended to install inside proot-distro or on PC." | tee -a "$LOG"
# Try metasploit via community script if user wants; skip automatic install to avoid breakage.
echo "To install Metasploit, use proot-distro Ubuntu and then follow metasploit-framework install there." | tee -a "$LOG"

# -------------------------
# Sniffing_and_Spoofing
# -------------------------
echo -e "\n==> 12) SNIFFING & SPOOFING tools" | tee -a "$LOG"
pkg install -y tcpdump 2>&1 | tee -a "$LOG" || true
pkg install -y ettercap 2>&1 | tee -a "$LOG" || true
# Wireshark GUI not available; use tshark if available
pkg install -y tshark 2>&1 | tee -a "$LOG" || true
echo "Wireshark GUI is not available in Termux; use tshark or run Wireshark on a PC." | tee -a "$LOG"

# -------------------------
# Post_Exploitation
# -------------------------
echo -e "\n==> 13) POST_EXPLOITATION tools" | tee -a "$LOG"
echo "Powersploit & Empire are Windows/.NET/Heavy. Consider running on full Linux or Windows VM." | tee -a "$LOG"

# -------------------------
# Forensics
# -------------------------
echo -e "\n==> 14) FORENSICS tools" | tee -a "$LOG"
pkg install -y sleuthkit 2>&1 | tee -a "$LOG" || true
echo "Autopsy (GUI) not suitable for Termux; use in Linux VM." | tee -a "$LOG"

# -------------------------
# Reporting & Social Engineering
# -------------------------
echo -e "\n==> 15) REPORTING & SOCIAL ENGINEERING tools" | tee -a "$LOG"
echo "dradis & magictree: prefer installing on full Linux" | tee -a "$LOG"
echo "set (Social-Engineer Toolkit) is heavy; see project docs and use proot-distro." | tee -a "$LOG"

# -------------------------
# Other languages & runtimes
# -------------------------
echo -e "\n==> 16) Install language runtimes (bash/python/perl/ruby/java/c/cpp/go/php/node)" | tee -a "$LOG"
pkg install -y python perl ruby openjdk-17 clang golang php nodejs -y 2>&1 | tee -a "$LOG" || true
echo "All major runtimes installed (if pkg supports them)." | tee -a "$LOG"

# -------------------------
# Final notes & summary
# -------------------------
echo -e "\n==> INSTALL SUMMARY (tail of log)" | tee -a "$LOG"
tail -n 60 "$LOG" || true
echo -e "\nDone. Review $LOG for details." | tee -a "$LOG"

echo -e "\nIMPORTANT NOTES:\n" | tee -a "$LOG"
cat <<'EOT' | tee -a "$LOG"
* Some tools (BurpSuite, Zenmap, Wireshark GUI, Metasploit, Autopsy, Maltego) are GUI or heavy;
  use proot-distro (Ubuntu) or a PC for reliable installation.
  Example:
    pkg install proot-distro
    proot-distro install ubuntu
    proot-distro login ubuntu
    # then inside ubuntu: apt update && apt install openjdk-11 nmap burpsuite metasploit-framework ...

* If a particular git clone or build fails: check disk space (df -h), check required libs, then try again.
* For gobuster wordlists, use ~/tools/wordlists/SecLists/Discovery/Web-Content/
* To run many tools from anywhere, add:
    export PATH="$HOME/.local/bin:$PATH"
  to ~/.profile or ~/.bashrc

EOT

echo -e "\nAll done. If any specific tool failed to build, tell me which one and paste the error tail and I'll help fix it." | tee -a "$LOG"
