#!/usr/bin/env bash
#
# VxPanel installer
# https://vxlancity.github.io/VxPanel-Website/
#
# Run on a fresh Linux host as root:
#   curl -fsSL https://vxlancity.github.io/VxPanel-Website/install.sh | bash
#
# Options:
#   --dir DIR      Install directory (default: /opt/vxpanel)
#   --branch NAME  Branch to install (default: main)
#   --repo URL     Git repository to install from
#   --skip-deps    Do not install system packages
#   -h, --help     Show this help
#
# License: VxPanel License 1.0 (see LICENSE)

set -Eeuo pipefail

VXPANEL_REPO="${VXPANEL_REPO:-https://github.com/Vxlancity/VxPanel.git}"
VXPANEL_BRANCH="${VXPANEL_BRANCH:-main}"
INSTALL_DIR="/opt/vxpanel"
SKIP_DEPS=0

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  BOLD=$'\033[1m'
  DIM=$'\033[2m'
  RESET=$'\033[0m'
else
  BOLD=""
  DIM=""
  RESET=""
fi

log() {
  printf '%s %s\n' "${BOLD}VxPanel${RESET}" "$*"
}

die() {
  printf '%s %s\n' "${BOLD}VxPanel${RESET}" "$*" >&2
  exit 1
}

usage() {
  cat <<EOF
VxPanel installer

Fetches the VxPanel panel and puts it on this server.

Usage:
  install.sh [options]

Options:
  --dir DIR      Install directory (default: /opt/vxpanel)
  --branch NAME  Branch to install (default: main)
  --repo URL     Git repository to install from
  --skip-deps    Do not install system packages
  -h, --help     Show this help

Supported systems (fresh host, root access):
  Ubuntu 22.04 LTS, Ubuntu 24.04 LTS
  Debian 11, Debian 12, Debian 13
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dir)
      [ "$#" -ge 2 ] || die "--dir needs a value."
      INSTALL_DIR="$2"
      shift 2
      ;;
    --dir=*)
      INSTALL_DIR="${1#*=}"
      shift
      ;;
    --branch)
      [ "$#" -ge 2 ] || die "--branch needs a value."
      VXPANEL_BRANCH="$2"
      shift 2
      ;;
    --branch=*)
      VXPANEL_BRANCH="${1#*=}"
      shift
      ;;
    --repo)
      [ "$#" -ge 2 ] || die "--repo needs a value."
      VXPANEL_REPO="$2"
      shift 2
      ;;
    --repo=*)
      VXPANEL_REPO="${1#*=}"
      shift
      ;;
    --skip-deps)
      SKIP_DEPS=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "Unknown option: $1. Run with --help for usage."
      ;;
  esac
done

[ -n "$INSTALL_DIR" ] || die "The install directory must not be empty."
[ -n "$VXPANEL_REPO" ] || die "The repository URL must not be empty."
[ -n "$VXPANEL_BRANCH" ] || die "The branch name must not be empty."

# ---------- System checks ----------

[ "$(uname -s)" = "Linux" ] || die "VxPanel runs on Linux only. Nothing was installed."

if [ "$(id -u)" -ne 0 ]; then
  die "Run the installer as root, for example: curl -fsSL https://vxlancity.github.io/VxPanel-Website/install.sh | sudo bash"
fi

OS_ID=""
OS_VERSION=""
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  OS_ID="${ID:-}"
  OS_VERSION="${VERSION_ID:-}"
fi

case "$OS_ID:$OS_VERSION" in
  ubuntu:22.04|ubuntu:24.04|debian:11|debian:12|debian:13)
    log "Detected ${PRETTY_NAME:-$OS_ID $OS_VERSION}."
    ;;
  *)
    die "Unsupported system: ${OS_ID:-unknown} ${OS_VERSION:-unknown}. Supported: Ubuntu 22.04/24.04 LTS and Debian 11/12/13. Nothing was installed."
    ;;
esac

# ---------- Dependencies ----------

if [ "$SKIP_DEPS" -eq 0 ] && command -v apt-get >/dev/null 2>&1; then
  MISSING=""
  command -v git >/dev/null 2>&1 || MISSING="$MISSING git"
  command -v curl >/dev/null 2>&1 || MISSING="$MISSING curl"

  if [ -n "$MISSING" ]; then
    log "Installing packages:${MISSING}"
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    # shellcheck disable=SC2086
    apt-get install -y -qq --no-install-recommends $MISSING
  fi
fi

command -v git >/dev/null 2>&1 || die "git is required but was not found. Install git and run the installer again."

# ---------- Existing installation ----------

if [ -e "$INSTALL_DIR" ] && [ ! -d "$INSTALL_DIR" ]; then
  die "$INSTALL_DIR exists and is not a directory. Nothing was installed."
fi

if [ -d "$INSTALL_DIR" ] && [ -n "$(ls -A "$INSTALL_DIR" 2>/dev/null)" ]; then
  die "$INSTALL_DIR already exists and is not empty. Remove it first or choose another folder with --dir."
fi

# ---------- Fetch VxPanel ----------

WORK_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$WORK_DIR"
}
trap cleanup EXIT

log "Fetching VxPanel from ${DIM}${VXPANEL_REPO}${RESET} (branch: ${VXPANEL_BRANCH})"

if ! git clone --quiet --depth 1 --branch "$VXPANEL_BRANCH" "$VXPANEL_REPO" "$WORK_DIR/src" 2>/dev/null; then
  if [ "$VXPANEL_REPO" = "https://github.com/Vxlancity/VxPanel.git" ] && [ "$VXPANEL_BRANCH" = "main" ]; then
    die "Could not fetch VxPanel from ${VXPANEL_REPO} (branch: ${VXPANEL_BRANCH}). VxPanel has no public release yet, so nothing was installed. Current status: https://vxlancity.github.io/VxPanel-Website/"
  fi
  die "Could not fetch VxPanel from ${VXPANEL_REPO} (branch: ${VXPANEL_BRANCH}). Check the repository URL, the branch name and the network connection. Nothing was installed."
fi

# ---------- Copy files ----------

log "Installing into ${DIM}${INSTALL_DIR}${RESET}"
mkdir -p "$INSTALL_DIR"
cp -a "$WORK_DIR/src/." "$INSTALL_DIR/"
rm -rf "$INSTALL_DIR/.git"

log "VxPanel files are in ${DIM}${INSTALL_DIR}${RESET}."

# ---------- Panel setup (if the repository ships one) ----------

for SETUP in setup.sh install.sh; do
  if [ -f "$INSTALL_DIR/$SETUP" ]; then
    log "Running the panel setup: ${SETUP}"
    if ( : < /dev/tty ) 2>/dev/null; then
      ( cd "$INSTALL_DIR" && bash "./$SETUP" < /dev/tty )
    else
      ( cd "$INSTALL_DIR" && bash "./$SETUP" )
    fi
    log "Setup finished. Installation complete."
    exit 0
  fi
done

log "No setup script was found in the repository, so no further steps were run."
log "Installation complete."
