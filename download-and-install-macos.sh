#! /bin/bash
#
# macOS (Homebrew) installer for DSD-FME, for Apple Silicon (/opt/homebrew)
# and Intel (/usr/local) Macs. Requires Homebrew: https://brew.sh
#
# Do not run this script as root; brew refuses to run as root and only the
# 'make install' steps need sudo.
#
cdir=$(pwd)
clear
printf "Digital Speech Decoder: Florida Man Edition - Auto Installer (macOS)\n
MBELib is considered a requirement on this build.
You must view the Patent Notice prior to continuing.
The Patent Notice can be found at the site below.
https://github.com/lwvmobile/mbelib#readme
Please confirm that you have viewed the patent notice by entering y below:\n\n"
read -r -p "Have you viewed the patent notice? y/N " ANSWER
ANSWER=$(printf "%s" "$ANSWER"|tr '[:upper:]' '[:lower:]')
if [ "$ANSWER" = "y" ]; then
  if [ "$(id -u)" = "0" ]; then
    printf "\nPlease do not run this script as root (Homebrew does not support it).\nExiting...\n\n"
    exit 2
  fi
  if ! command -v brew >/dev/null 2>&1; then
    printf "\nHomebrew is required, please install it from https://brew.sh and re-run this script.\nExiting...\n\n"
    exit 2
  fi
  # Homebrew prefix is /opt/homebrew on Apple Silicon and /usr/local on Intel;
  # CMakeLists.txt asks brew for it, so nothing arch specific is needed here.
  NCPU=$(sysctl -n hw.ncpu)
  brew update
  brew install cmake pkgconf git libsndfile ncurses pulseaudio fftw socat libusb librtlsdr codec2
  git clone https://github.com/lwvmobile/mbelib
  cd mbelib || exit 1
  git checkout ambe_tones
  mkdir build
  cd build || exit 1
  cmake ..
  make -j "$NCPU"
  sudo make install
  cd "$cdir" || exit 1
  git clone https://github.com/lwvmobile/dsd-fme
  cd dsd-fme || exit 1
  #git checkout audio_work
  mkdir build
  cd build || exit 1
  cmake ..
  make -j "$NCPU"
  sudo make install
  printf "\nDSD-FME installed to /usr/local/bin/dsd-fme.\n"
  printf "Start the PulseAudio daemon before running: brew services start pulseaudio\n"
  printf "(or run 'pulseaudio --start' for the current session).\n\n"
else
  printf "\nSorry, you cannot build DSD-FME without acknowledging the Patent Notice.\nExiting...\n\n"
  exit 2
fi
