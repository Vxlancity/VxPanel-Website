#!/usr/bin/env bash
#
# VxPanel installer
#
# Installs VxPanel on a fresh Debian or Ubuntu server:
#   - installs the needed tools (git, curl, ca-certificates)
#   - downloads VxPanel into /opt/vxpanel (or copies a local checkout)
#   - runs setup.sh (Node.js 22, dependencies, .env, owner, systemd service)
#   - creates a node enrollment token and stores only its SHA-256 hash in .env
#
# The enrollment token is a one-time secret that a server or node sends to
# POST /api/v1/enroll to register itself with this panel. It is printed once
# and never written to a log file. Each enrolled node gets its own node key.
#
# Usage:
#   sudo bash install.sh [options]
#
# The default panel repository is public: https://github.com/Vxlancity/VxPanel.git
# No GitHub token is needed for it. This installer repository is private, but
# install.sh is downloaded separately and does not need a token for the panel.
# A token is only needed for a private repository given with --repo.
#
# Options:
#   --dir DIR            Install folder (default: /opt/vxpanel)
#   --repo URL           Git repository to clone (default: https://github.com/Vxlancity/VxPanel.git)
#   --ref REF            Branch or tag to clone (default: main)
#   --github-token-file FILE  Read a GitHub token from FILE (only for a private --repo)
#   --source DIR         Copy VxPanel from a local folder instead of cloning
#   --port PORT          Port for the panel (default: 3001)
#   --email EMAIL        Owner e-mail address (default: owner@vxpanel.local)
#   --name NAME          Owner display name (default: Owner)
#   --password-stdin     Read the owner password from standard input (passed to setup.sh)
#   --token TOKEN        Use this enrollment token instead of generating one
#   --token-stdin        Read the enrollment token from standard input (first line)
#   --token-file FILE    Read the enrollment token from a file
#   --token-out FILE     Write the generated enrollment token to FILE (mode 600, no log)
#   --rotate-token       Create a new enrollment token (the old one stops working)
#   --force-unsupported  Continue on an unsupported system (test run, warns)
#   --no-service         Local install only: no root, no systemd, no start
#   --uninstall          Stop and remove the service and the install folder
#   --keep-data          With --uninstall: keep data/ and .env
#   -h, --help           Show this help
#
# License: VxPanel License 1.0 (see LICENSE)

set -Eeuo pipefail

SERVICE_NAME="vxpanel"
APP_USER="vxpanel"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
SCRIPT_SOURCE="${BASH_SOURCE[0]:-}"
if [ -n "$SCRIPT_SOURCE" ]; then
  SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_SOURCE")" 2>/dev/null && pwd || pwd)"
else
  # Running from a pipe (curl ... | bash): there is no script path.
  SCRIPT_DIR="$(pwd)"
fi
LOCAL_CHECKOUT=0
if [ -f "${SCRIPT_DIR}/package.json" ] && [ -f "${SCRIPT_DIR}/server.js" ]; then
  LOCAL_CHECKOUT=1
fi

INSTALL_DIR=""
INSTALL_DIR_SET=0
SOURCE_DIR=""
DEFAULT_REPO_URL="https://github.com/Vxlancity/VxPanel.git"
REPO_URL="$DEFAULT_REPO_URL"
REF="main"
PORT=""
PORT_SET=0
OWNER_EMAIL=""
OWNER_NAME=""
PASSWORD_STDIN=0
NO_SERVICE=0
FORCE_UNSUPPORTED=0
TOKEN_VALUE=""
TOKEN_STDIN=0
TOKEN_FILE=""
TOKEN_OUT=""
TOKEN_OUT_SET=0
ROTATE_TOKEN=0
TOKEN_PROVIDED=0
GITHUB_TOKEN_FILE=""
GITHUB_TOKEN_VALUE=""
UNINSTALL=0
KEEP_DATA=0
NODE_BIN=""
GENERATED_TOKEN=""
SHOW_TOKEN=0
TOKEN_NOTE=""

is_vxpanel_dir() {
  [ -d "$1" ] || return 1
  [ -f "$1/.vxpanel-install" ] && return 0
  [ -f "$1/server.js" ] && [ -f "$1/setup.sh" ] && \
    grep -q '"name"[[:space:]]*:[[:space:]]*"vxpanel"' "$1/package.json" 2>/dev/null
}

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  BOLD=$'\033[1m'
  YELLOW=$'\033[33m'
  RED=$'\033[31m'
  RESET=$'\033[0m'
else
  BOLD=""
  YELLOW=""
  RED=""
  RESET=""
fi

log() {
  printf '%s %s\n' "${BOLD}VxPanel${RESET}" "$*"
}

warn() {
  printf '%s %s\n' "${BOLD}VxPanel${YELLOW} warning${RESET}" "$*" >&2
}

die() {
  printf '%s %s\n' "${BOLD}VxPanel${RED} error${RESET}" "$*" >&2
  exit 1
}

on_error() {
  local code=$?
  local line="${1:-?}"
  printf '%s %s\n' "${BOLD}VxPanel${RED} error${RESET}" "Installer stopped at line ${line} (exit code ${code}). Read the message above, fix the cause and run install.sh again." >&2
}

trap 'on_error "$LINENO"' ERR

usage() {
  cat <<EOF
VxPanel installer

Usage:
  install.sh [options]

Options:
  --dir DIR            Install folder (default: /opt/vxpanel)
  --repo URL           Git repository to clone
                       (default: https://github.com/Vxlancity/VxPanel.git)
  --ref REF            Branch or tag to clone (default: main)
  --github-token-file FILE
                       Read a GitHub token from FILE (only for a private --repo)
  --source DIR         Copy VxPanel from a local folder instead of cloning
  --port PORT          Port for the panel (default: 3001)
  --email EMAIL        Owner e-mail address (default: owner@vxpanel.local)
  --name NAME          Owner display name (default: Owner)
  --password-stdin     Read the owner password from standard input
  --token TOKEN        Use this enrollment token instead of generating one
                       (needs the vxe_ prefix; visible in the process list)
  --token-stdin        Read the enrollment token from standard input (first line)
  --token-file FILE    Read the enrollment token from a file (safer than --token)
  --token-out FILE     Write the token to FILE (mode 600, no log)
  --rotate-token       Create a new enrollment token (the old one stops working)
  --force-unsupported  Continue on an unsupported system (test run, warns)
  --no-service         Local install only: no root, no systemd, no start
  --uninstall          Stop and remove the service and the install folder
  --keep-data          With --uninstall: keep data/ and .env
  -h, --help           Show this help

Repository and token:
  The default panel repository is public: https://github.com/Vxlancity/VxPanel.git
  (branch main). No GitHub token is needed. This installer repository is
  private; install.sh is downloaded from it separately.
  Only if you pass a private repository with --repo, create a GitHub token
  that can read it (fine-grained: Contents = Read; classic: repo scope) and
  pass it with VXPANEL_GITHUB_TOKEN=... or --github-token-file FILE. The
  installer gives the token to git through a temporary helper, not on the
  command line, and does not save or print it.

Supported systems (full install, root access):
  Ubuntu 22.04 LTS, Ubuntu 24.04 LTS
  Debian 11, Debian 12, Debian 13
  On any other system the installer asks on the terminal whether to try it
  anyway (default: No). This is a test run and not everything will work.
  Without a terminal (no TTY) it stops, unless --force-unsupported is set.

The enrollment token:
  install.sh creates a random token (vxe_...) or takes your own token with
  --token-stdin or --token-file (both keep the token out of the shell history
  and the process list; --token puts it into the process list). A token must
  start with vxe_, contain only letters, digits, - and _ and have 24 to 200
  characters. Only its SHA-256 hash is written to .env (ENROLL_TOKEN_HASH).
  The plain token is printed once at the end and is never written to a log.
  A server sends it as a Bearer token to POST /api/v1/enroll and gets its own
  node key back.

Exit codes: 0 = success, 1 = error (message on standard error)
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dir)
      [ "$#" -ge 2 ] || die "--dir needs a value."
      INSTALL_DIR="$2"; INSTALL_DIR_SET=1; shift 2 ;;
    --dir=*)
      INSTALL_DIR="${1#*=}"; INSTALL_DIR_SET=1; shift ;;
    --repo)
      [ "$#" -ge 2 ] || die "--repo needs a value."
      REPO_URL="$2"; shift 2 ;;
    --repo=*)
      REPO_URL="${1#*=}"; shift ;;
    --ref)
      [ "$#" -ge 2 ] || die "--ref needs a value."
      REF="$2"; shift 2 ;;
    --ref=*)
      REF="${1#*=}"; shift ;;
    --github-token-file)
      [ "$#" -ge 2 ] || die "--github-token-file needs a value."
      GITHUB_TOKEN_FILE="$2"; shift 2 ;;
    --github-token-file=*)
      GITHUB_TOKEN_FILE="${1#*=}"; shift ;;
    --source)
      [ "$#" -ge 2 ] || die "--source needs a value."
      SOURCE_DIR="$2"; shift 2 ;;
    --source=*)
      SOURCE_DIR="${1#*=}"; shift ;;
    --port)
      [ "$#" -ge 2 ] || die "--port needs a value."
      PORT="$2"; PORT_SET=1; shift 2 ;;
    --port=*)
      PORT="${1#*=}"; PORT_SET=1; shift ;;
    --email)
      [ "$#" -ge 2 ] || die "--email needs a value."
      OWNER_EMAIL="$2"; shift 2 ;;
    --email=*)
      OWNER_EMAIL="${1#*=}"; shift ;;
    --name)
      [ "$#" -ge 2 ] || die "--name needs a value."
      OWNER_NAME="$2"; shift 2 ;;
    --name=*)
      OWNER_NAME="${1#*=}"; shift ;;
    --password-stdin)
      PASSWORD_STDIN=1; shift ;;
    --token)
      [ "$#" -ge 2 ] || die "--token needs a value."
      TOKEN_VALUE="$2"; TOKEN_PROVIDED=1; shift 2 ;;
    --token=*)
      TOKEN_VALUE="${1#*=}"; TOKEN_PROVIDED=1; shift ;;
    --token-stdin)
      TOKEN_STDIN=1; TOKEN_PROVIDED=1; shift ;;
    --token-file)
      [ "$#" -ge 2 ] || die "--token-file needs a value."
      TOKEN_FILE="$2"; TOKEN_PROVIDED=1; shift 2 ;;
    --token-file=*)
      TOKEN_FILE="${1#*=}"; TOKEN_PROVIDED=1; shift ;;
    --token-out)
      [ "$#" -ge 2 ] || die "--token-out needs a value."
      TOKEN_OUT="$2"; TOKEN_OUT_SET=1; shift 2 ;;
    --token-out=*)
      TOKEN_OUT="${1#*=}"; TOKEN_OUT_SET=1; shift ;;
    --rotate-token)
      ROTATE_TOKEN=1; shift ;;
    --force-unsupported)
      FORCE_UNSUPPORTED=1; shift ;;
    --no-service)
      NO_SERVICE=1; shift ;;
    --uninstall)
      UNINSTALL=1; shift ;;
    --keep-data)
      KEEP_DATA=1; shift ;;
    -h|--help)
      usage; exit 0 ;;
    *)
      die "Unknown option: $1. Run with --help for usage." ;;
  esac
done

if [ "$PORT_SET" -eq 1 ]; then
  case "$PORT" in
    ''|*[!0-9]*) die "The port must be a number between 1 and 65535." ;;
  esac
  if [ "$PORT" -lt 1 ] || [ "$PORT" -gt 65535 ]; then
    die "The port must be a number between 1 and 65535."
  fi
fi

if [ -n "$SOURCE_DIR" ] && [ -n "$REPO_URL" ] && [ "$REPO_URL" != "$DEFAULT_REPO_URL" ]; then
  die "Use either --source or --repo, not both."
fi

if [ "$TOKEN_PROVIDED" -eq 1 ] && [ "$ROTATE_TOKEN" -eq 1 ]; then
  die "Use either a token option or --rotate-token, not both."
fi

AS_ROOT=0
if [ "$(id -u)" -eq 0 ]; then
  AS_ROOT=1
fi

# ---------- Uninstall ----------

if [ "$UNINSTALL" -eq 1 ]; then
  if [ "$NO_SERVICE" -eq 0 ] && [ "$AS_ROOT" -ne 1 ]; then
    die "Run install.sh --uninstall as root, for example: sudo bash install.sh --uninstall"
  fi
  if [ "$INSTALL_DIR_SET" -eq 0 ]; then
    if [ "$NO_SERVICE" -eq 1 ] && [ "$LOCAL_CHECKOUT" -eq 1 ]; then
      INSTALL_DIR="$SCRIPT_DIR"
    else
      INSTALL_DIR="/opt/vxpanel"
    fi
  fi
  [ -n "$INSTALL_DIR" ] && [ "$INSTALL_DIR" != "/" ] || die "Refusing to uninstall ${INSTALL_DIR:-/}."
  # Never remove a folder that is not a VxPanel install. This protects /etc,
  # /home or any other folder from a wrong --dir value.
  if [ -d "$INSTALL_DIR" ]; then
    if ! is_vxpanel_dir "$INSTALL_DIR"; then
      die "Refusing to uninstall ${INSTALL_DIR}: it is not a VxPanel install folder."
    fi
  fi
  if [ "$NO_SERVICE" -eq 0 ]; then
    log "Stopping the ${SERVICE_NAME} service ..."
    systemctl stop "$SERVICE_NAME" >/dev/null 2>&1 || true
    systemctl disable "$SERVICE_NAME" >/dev/null 2>&1 || true
    rm -f "$SERVICE_FILE"
    systemctl daemon-reload >/dev/null 2>&1 || true
  fi
  if [ -d "$INSTALL_DIR" ]; then
    if [ "$KEEP_DATA" -eq 1 ]; then
      log "Removing VxPanel from ${INSTALL_DIR} and keeping data/ and .env ..."
      find "$INSTALL_DIR" -mindepth 1 -maxdepth 1 ! -name data ! -name .env ! -name .vxpanel-install -exec rm -rf {} +
    else
      log "Removing ${INSTALL_DIR} ..."
      rm -rf "$INSTALL_DIR"
    fi
  fi
  if [ "$NO_SERVICE" -eq 0 ] && [ "$KEEP_DATA" -eq 0 ]; then
    # Only remove the service user when it really belongs to this install folder.
    if id -u "$APP_USER" >/dev/null 2>&1; then
      APP_USER_HOME="$(getent passwd "$APP_USER" 2>/dev/null | cut -d: -f6 || true)"
      if [ "$APP_USER_HOME" = "$INSTALL_DIR" ]; then
        userdel "$APP_USER" >/dev/null 2>&1 || true
      else
        warn "Keeping the existing user ${APP_USER}: its home folder (${APP_USER_HOME:-unknown}) is not ${INSTALL_DIR}."
      fi
    fi
  fi
  if [ "$KEEP_DATA" -eq 1 ]; then
    log "The VxPanel service and files were removed."
    log "Kept: ${INSTALL_DIR}/data and ${INSTALL_DIR}/.env"
    exit 0
  fi
  log "VxPanel was uninstalled."
  exit 0
fi

# ---------- Default install folder ----------

if [ "$INSTALL_DIR_SET" -eq 0 ]; then
  if [ "$NO_SERVICE" -eq 1 ] && [ "$LOCAL_CHECKOUT" -eq 1 ]; then
    INSTALL_DIR="$SCRIPT_DIR"
  else
    INSTALL_DIR="/opt/vxpanel"
  fi
fi

if [ "$NO_SERVICE" -eq 0 ] && [ "$LOCAL_CHECKOUT" -eq 1 ] && [ -z "$SOURCE_DIR" ] && [ "$INSTALL_DIR" = "$SCRIPT_DIR" ]; then
  SOURCE_DIR="$SCRIPT_DIR"
fi
if [ -z "$INSTALL_DIR" ] || [ "$INSTALL_DIR" = "/" ]; then
  die "Invalid install folder. Use --dir /opt/vxpanel."
fi

# ---------- System checks ----------

[ "$(uname -s)" = "Linux" ] || die "VxPanel runs on Linux only. Nothing was installed."

if [ "$NO_SERVICE" -eq 0 ] && [ "$AS_ROOT" -ne 1 ]; then
  die "Run install.sh as root, for example: sudo bash install.sh (or use --no-service for a local install)."
fi

OS_ID=""
OS_VERSION=""
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  OS_ID="${ID:-}"
  OS_VERSION="${VERSION_ID:-}"
fi

HAS_TTY=0
if [ -t 0 ] || [ -t 1 ]; then
  if { exec 9<>/dev/tty; } 2>/dev/null; then
    HAS_TTY=1
  fi
fi

ask_unsupported_confirm() {
  # Ask on the terminal. Default is No. Only an explicit yes continues.
  local answer=""
  printf '%s\n' "" >&9
  printf '%s\n' "VxPanel warning: This system is not supported yet (${OS_ID:-unknown} ${OS_VERSION:-unknown})." >&9
  printf '%s\n' "Supported: Ubuntu 22.04/24.04 LTS and Debian 11/12/13." >&9
  printf '%s\n' "This is a test run. Not everything will work." >&9
  printf '%s' "Try the installation anyway? [y/N]: " >&9
  IFS= read -r answer <&9 || answer=""
  answer="$(printf '%s' "$answer" | tr -d '[:space:]')"
  case "$answer" in
    y|Y|yes|YES|Yes|ja|JA|Ja) return 0 ;;
    *) return 1 ;;
  esac
}

if [ "$NO_SERVICE" -eq 0 ]; then
  case "${OS_ID}:${OS_VERSION}" in
    ubuntu:22.04|ubuntu:24.04|debian:11|debian:12|debian:13)
      log "Detected ${PRETTY_NAME:-$OS_ID $OS_VERSION}."
      ;;
    *)
      UNSUPPORTED_MSG="Unsupported system: ${OS_ID:-unknown} ${OS_VERSION:-unknown}. Supported: Ubuntu 22.04/24.04 LTS and Debian 11/12/13."
      if [ "$FORCE_UNSUPPORTED" -eq 1 ]; then
        warn "${UNSUPPORTED_MSG} Continuing because --force-unsupported is set. This is a test run: not everything will work."
      elif [ "$HAS_TTY" -eq 1 ]; then
        if ask_unsupported_confirm; then
          FORCE_UNSUPPORTED=1
          warn "${UNSUPPORTED_MSG} Continuing as a test run because you answered yes: not everything will work."
        else
          die "${UNSUPPORTED_MSG} Nothing was installed. Use --force-unsupported to try it anyway (test run)."
        fi
      else
        die "${UNSUPPORTED_MSG} Nothing was installed. No terminal for a question; use --force-unsupported to try it anyway (test run)."
      fi
      ;;
  esac
  [ -d /run/systemd/system ] || die "systemd was not found on this system. VxPanel needs systemd for the vxpanel service. Nothing was installed."
else
  log "Local install mode (--no-service): no root, no systemd, the panel is not started."
fi

# ---------- Tools ----------

need_cmd() {
  command -v "$1" >/dev/null 2>&1
}

install_tools() {
  local missing=()
  for tool in "$@"; do
    need_cmd "$tool" || missing+=("$tool")
  done
  [ "${#missing[@]}" -gt 0 ] || return 0
  [ "$NO_SERVICE" -eq 0 ] || die "Missing tools: ${missing[*]}. Install them and run install.sh again."
  export DEBIAN_FRONTEND=noninteractive
  log "Installing tools with apt: ${missing[*]} ..."
  apt-get update -qq || die "apt-get update failed. Check the network connection and the package sources."
  local pkgs=()
  for tool in "${missing[@]}"; do
    case "$tool" in
      curl) pkgs+=(curl ca-certificates) ;;
      git) pkgs+=(git ca-certificates) ;;
      *) pkgs+=("$tool") ;;
    esac
  done
  apt-get install -y -qq --no-install-recommends "${pkgs[@]}" || die "Could not install: ${pkgs[*]}"
}

# ---------- Get the VxPanel files ----------

provided_token() {
  if [ -n "$TOKEN_VALUE" ] && [ "$TOKEN_STDIN" -eq 1 ]; then
    die "Use only one of --token, --token-stdin and --token-file."
  fi
  if [ -n "$TOKEN_VALUE" ] && [ -n "$TOKEN_FILE" ]; then
    die "Use only one of --token, --token-stdin and --token-file."
  fi
  if [ "$TOKEN_STDIN" -eq 1 ] && [ -n "$TOKEN_FILE" ]; then
    die "Use only one of --token, --token-stdin and --token-file."
  fi
}

if [ "$TOKEN_PROVIDED" -eq 1 ]; then
  provided_token
  if [ -n "$TOKEN_FILE" ]; then
    [ -r "$TOKEN_FILE" ] || die "Token file not found: ${TOKEN_FILE}"
    TOKEN_VALUE="$(head -n 1 "$TOKEN_FILE" | tr -d '\r\n')"
  elif [ "$TOKEN_STDIN" -eq 1 ]; then
    IFS= read -r TOKEN_VALUE || TOKEN_VALUE=""
    TOKEN_VALUE="${TOKEN_VALUE%$'\r'}"
  fi
  [ -n "$TOKEN_VALUE" ] || die "The enrollment token is empty."
  # The error messages never echo the token value.
  case "$TOKEN_VALUE" in
    *[[:space:]]*) die "The enrollment token must not contain spaces." ;;
  esac
  case "$TOKEN_VALUE" in
    vxe_*) ;;
    *) die "The enrollment token must start with vxe_." ;;
  esac
  [ "${#TOKEN_VALUE}" -ge 24 ] || die "The enrollment token must have at least 24 characters."
  [ "${#TOKEN_VALUE}" -le 200 ] || die "The enrollment token must have at most 200 characters."
  case "$TOKEN_VALUE" in
    vxe_*[!A-Za-z0-9_-]*) die "The enrollment token may only contain letters, digits, - and _." ;;
  esac
fi

GITHUB_TOKEN_VALUE="${VXPANEL_GITHUB_TOKEN:-${GITHUB_TOKEN:-}}"
if [ -n "$GITHUB_TOKEN_FILE" ]; then
  [ -r "$GITHUB_TOKEN_FILE" ] || die "GitHub token file not found: ${GITHUB_TOKEN_FILE}"
  GITHUB_TOKEN_VALUE="$(head -n 1 "$GITHUB_TOKEN_FILE" | tr -d '\r\n')"
fi
if [ -n "$GITHUB_TOKEN_VALUE" ]; then
  # The error message never echoes the token value.
  case "$GITHUB_TOKEN_VALUE" in
    *[[:space:]]*) die "The GitHub token must not contain spaces." ;;
  esac
fi

INSTALL_TOOLS=()
if [ -n "$SOURCE_DIR" ]; then
  [ -d "$SOURCE_DIR" ] || die "Source folder not found: ${SOURCE_DIR}"
  [ -f "${SOURCE_DIR}/package.json" ] && [ -f "${SOURCE_DIR}/server.js" ] && [ -f "${SOURCE_DIR}/setup.sh" ] \
    || die "${SOURCE_DIR} is not a VxPanel folder (package.json, server.js and setup.sh are missing)."
  SOURCE_DIR="$(cd "$SOURCE_DIR" && pwd)"
  [ "$SOURCE_DIR" != "$INSTALL_DIR" ] && INSTALL_TOOLS=(tar)
else
  if [ -f "${INSTALL_DIR}/package.json" ] && [ -f "${INSTALL_DIR}/server.js" ] && [ -f "${INSTALL_DIR}/setup.sh" ]; then
    log "Reusing the existing VxPanel files in ${INSTALL_DIR}."
  else
    [ "$NO_SERVICE" -eq 0 ] || die "Run install.sh from a VxPanel folder or pass --source DIR."
    INSTALL_TOOLS=(git)
  fi
fi

if [ "${#INSTALL_TOOLS[@]}" -gt 0 ]; then
  install_tools "${INSTALL_TOOLS[@]}"
fi

if [ -z "$SOURCE_DIR" ] && ! { [ -f "${INSTALL_DIR}/package.json" ] && [ -f "${INSTALL_DIR}/server.js" ] && [ -f "${INSTALL_DIR}/setup.sh" ]; }; then
  log "Downloading VxPanel (${REF}) into ${INSTALL_DIR} ..."
  PARENT_DIR="$(dirname "$INSTALL_DIR")"
  mkdir -p "$PARENT_DIR" || die "Could not create ${PARENT_DIR}."
  if [ -e "$INSTALL_DIR" ] && [ "$(ls -A "$INSTALL_DIR" 2>/dev/null | wc -l)" -gt 0 ]; then
    die "${INSTALL_DIR} already exists and is not empty. Remove it or pick another folder with --dir."
  fi
  rm -rf "$INSTALL_DIR"
  CLONE_OK=0
  case "$REPO_URL" in
    https://github.com/*)
      if [ -n "$GITHUB_TOKEN_VALUE" ]; then
        # Give the token to git through a temporary askpass helper. It stays
        # out of the command line, the remote URL and the logs.
        ASKPASS="$(mktemp)" || die "Could not create a temporary file for git."
        chmod 700 "$ASKPASS" || { rm -f "$ASKPASS"; die "Could not create a temporary file for git."; }
        cat > "$ASKPASS" <<'ASKPASS_EOF'
#!/bin/sh
case "$1" in
  *Username*) printf '%s\n' "x-access-token" ;;
  *) printf '%s\n' "${VXPANEL_CLONE_TOKEN:-}" ;;
esac
ASKPASS_EOF
        if GIT_ASKPASS="$ASKPASS" GIT_TERMINAL_PROMPT=0 VXPANEL_CLONE_TOKEN="$GITHUB_TOKEN_VALUE" \
          git -c credential.helper= clone --quiet --depth 1 --branch "$REF" -- "$REPO_URL" "$INSTALL_DIR"; then
          CLONE_OK=1
        fi
        rm -f "$ASKPASS"
        unset VXPANEL_CLONE_TOKEN
      elif git clone --quiet --depth 1 --branch "$REF" -- "$REPO_URL" "$INSTALL_DIR"; then
        CLONE_OK=1
      fi
      ;;
    *)
      if git clone --quiet --depth 1 --branch "$REF" -- "$REPO_URL" "$INSTALL_DIR"; then
        CLONE_OK=1
      fi
      ;;
  esac
  if [ "$CLONE_OK" -ne 1 ]; then
    rm -rf "$INSTALL_DIR"
    die "Could not download VxPanel from ${REPO_URL} (ref ${REF}). Check the network and the repository access, or pass --source DIR. For a private repository, pass a GitHub token with --github-token-file FILE or set VXPANEL_GITHUB_TOKEN."
  fi
  unset GITHUB_TOKEN_VALUE
  log "VxPanel downloaded."
elif [ -n "$SOURCE_DIR" ] && [ "$SOURCE_DIR" != "$INSTALL_DIR" ]; then
  log "Copying VxPanel from ${SOURCE_DIR} to ${INSTALL_DIR} ..."
  mkdir -p "$INSTALL_DIR" || die "Could not create ${INSTALL_DIR}."
  ( cd "$SOURCE_DIR" && tar -cf - --exclude='.git' --exclude='node_modules' --exclude='data' --exclude='.env' . ) \
    | ( cd "$INSTALL_DIR" && tar -xf - ) || die "Could not copy the VxPanel files to ${INSTALL_DIR}."
fi

for required in package.json server.js setup.sh src scripts public; do
  [ -e "${INSTALL_DIR}/${required}" ] || die "${INSTALL_DIR}/${required} is missing."
done

# Keep a copy of install.sh in the install folder for --uninstall and
# --rotate-token. The panel repository does not contain install.sh.
if [ -n "$SCRIPT_SOURCE" ] && [ -f "$SCRIPT_SOURCE" ]; then
  SCRIPT_ABS="$(cd "$(dirname "$SCRIPT_SOURCE")" 2>/dev/null && pwd)/$(basename "$SCRIPT_SOURCE")"
  if [ -d "$INSTALL_DIR" ] && [ "$SCRIPT_ABS" != "$(cd "$INSTALL_DIR" && pwd)/install.sh" ]; then
    cp "$SCRIPT_ABS" "${INSTALL_DIR}/install.sh" 2>/dev/null && chmod 755 "${INSTALL_DIR}/install.sh" 2>/dev/null || true
  fi
fi

NODE_BIN="$(command -v node || true)"
if [ -z "$NODE_BIN" ] || [ "$("$NODE_BIN" -p "process.versions.node.split('.')[0]" 2>/dev/null || echo 0)" -lt 22 ]; then
  # setup.sh installs Node.js 22 when needed; look it up again afterwards.
  NODE_BIN=""
fi

# ---------- Run setup.sh ----------

SETUP_ARGS=()
[ "$PORT_SET" -eq 1 ] && SETUP_ARGS+=(--port "$PORT")
[ -n "$OWNER_EMAIL" ] && SETUP_ARGS+=(--email "$OWNER_EMAIL")
[ -n "$OWNER_NAME" ] && SETUP_ARGS+=(--name "$OWNER_NAME")
[ "$PASSWORD_STDIN" -eq 1 ] && SETUP_ARGS+=(--password-stdin)
[ "$FORCE_UNSUPPORTED" -eq 1 ] && SETUP_ARGS+=(--force-unsupported)
[ "$NO_SERVICE" -eq 1 ] && SETUP_ARGS+=(--no-service)

log "Running setup.sh ..."
( cd "$INSTALL_DIR" && bash ./setup.sh "${SETUP_ARGS[@]}" ) || die "setup.sh failed. Read the message above and run install.sh again."

ENV_FILE="${INSTALL_DIR}/.env"
DATA_DIR="${INSTALL_DIR}/data"
[ -f "$ENV_FILE" ] || die "setup.sh did not create ${ENV_FILE}."
NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || die "Node.js was not found after setup.sh."

# Mark this folder as a VxPanel install (the uninstaller checks this marker).
printf 'VxPanel install folder\n' > "${INSTALL_DIR}/.vxpanel-install" || die "Could not write ${INSTALL_DIR}/.vxpanel-install."

# Enforce the secret file permissions even when the files came from an older
# install or were changed by hand.
mkdir -p "$DATA_DIR" || die "Could not create the data folder ${DATA_DIR}."
chmod 640 "$ENV_FILE" 2>/dev/null || die "Could not set the permissions of ${ENV_FILE}."
chmod 700 "$DATA_DIR" 2>/dev/null || true
if [ "$NO_SERVICE" -eq 0 ]; then
  chown "${APP_USER}:${APP_USER}" "$ENV_FILE" "$DATA_DIR" "${INSTALL_DIR}/.vxpanel-install" 2>/dev/null || true
fi
if [ -f "${DATA_DIR}/db.json" ]; then
  chmod 600 "${DATA_DIR}/db.json" 2>/dev/null || true
  if [ "$NO_SERVICE" -eq 0 ]; then
    chown "${APP_USER}:${APP_USER}" "${DATA_DIR}/db.json" 2>/dev/null || true
  fi
fi

# ---------- Enrollment token ----------

token_hash() {
  printf '%s' "$1" | "$NODE_BIN" -e "
    let data = '';
    process.stdin.setEncoding('utf8');
    process.stdin.on('data', (c) => { data += c; });
    process.stdin.on('end', () => {
      process.stdout.write(require('node:crypto').createHash('sha256').update(data).digest('hex'));
    });
  "
}

EXISTING_HASH="$(grep -E '^ENROLL_TOKEN_HASH=' "$ENV_FILE" | tail -n 1 | cut -d= -f2- | tr -d '[:space:]' || true)"
NEW_HASH=""

if [ "$TOKEN_PROVIDED" -eq 1 ]; then
  NEW_HASH="$(token_hash "$TOKEN_VALUE")"
  GENERATED_TOKEN="$TOKEN_VALUE"
  SHOW_TOKEN=0
  TOKEN_NOTE="using the token you provided"
elif [ -n "$EXISTING_HASH" ] && [ "$ROTATE_TOKEN" -eq 0 ]; then
  log "An enrollment token hash already exists in .env. Keeping it (use --rotate-token to create a new token)."
  NEW_HASH="$EXISTING_HASH"
  TOKEN_NOTE="kept from the earlier install"
else
  GENERATED_TOKEN="vxe_$("$NODE_BIN" -e "process.stdout.write(require('node:crypto').randomBytes(32).toString('base64url'))")"
  [ "${#GENERATED_TOKEN}" -ge 40 ] || die "Could not generate an enrollment token."
  NEW_HASH="$(token_hash "$GENERATED_TOKEN")"
  SHOW_TOKEN=1
  TOKEN_NOTE="new token, shown only this once"
fi

[ "${#NEW_HASH}" -eq 64 ] || die "Could not hash the enrollment token."

if [ "$EXISTING_HASH" != "$NEW_HASH" ]; then
  if [ "$ROTATE_TOKEN" -eq 1 ] && [ -n "$EXISTING_HASH" ]; then
    log "Rotating the enrollment token. The old token stops working after the panel restarts."
  fi
  TMP_ENV="$(mktemp "${INSTALL_DIR}/.env.XXXXXX")" || die "Could not write ${ENV_FILE}."
  {
    if [ -f "$ENV_FILE" ]; then
      grep -v -E '^ENROLL_TOKEN_HASH=' "$ENV_FILE" || true
    fi
    printf 'ENROLL_TOKEN_HASH=%s\n' "$NEW_HASH"
  } > "$TMP_ENV" || { rm -f "$TMP_ENV"; die "Could not write ${ENV_FILE}."; }
  chmod 640 "$TMP_ENV" 2>/dev/null || true
  if [ "$NO_SERVICE" -eq 0 ]; then
    chown "${APP_USER}:${APP_USER}" "$TMP_ENV" 2>/dev/null || true
  fi
  mv -f "$TMP_ENV" "$ENV_FILE" || die "Could not replace ${ENV_FILE}."
  log "Saved the enrollment token hash in ${ENV_FILE} (mode 640)."
else
  log "The enrollment token hash is already up to date."
fi
unset NEW_HASH EXISTING_HASH

# Reset the rate limit window on the running panel: restart it.
if [ "$NO_SERVICE" -eq 0 ]; then
  log "Restarting the ${SERVICE_NAME} service ..."
  systemctl restart "$SERVICE_NAME" || die "Could not restart ${SERVICE_NAME}. Run 'journalctl -u ${SERVICE_NAME} -n 50' for details."
  PORT_NOW="$(grep -E '^PORT=' "$ENV_FILE" | tail -n 1 | cut -d= -f2 | tr -d '[:space:]' || true)"
  [ -n "$PORT_NOW" ] || PORT_NOW="3001"
  STARTED=0
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    sleep 1
    if systemctl is-active --quiet "$SERVICE_NAME" && "$NODE_BIN" -e "
      const http = require('node:http');
      const req = http.get({ host: '127.0.0.1', port: Number(process.argv[1]), path: '/login', timeout: 2500 }, (res) => {
        res.resume();
        process.exit(res.statusCode === 200 ? 0 : 1);
      });
      req.on('timeout', () => { req.destroy(); process.exit(1); });
      req.on('error', () => process.exit(1));
    " "$PORT_NOW" >/dev/null 2>&1; then
      STARTED=1
      break
    fi
  done
  [ "$STARTED" -eq 1 ] || die "The ${SERVICE_NAME} service did not answer after the restart. Run 'journalctl -u ${SERVICE_NAME} -n 50' for details."
fi

if [ "$TOKEN_OUT_SET" -eq 1 ]; then
  if [ -n "$GENERATED_TOKEN" ]; then
    if [ -d "$TOKEN_OUT" ]; then
      die "The token output path ${TOKEN_OUT} is a folder."
    fi
    # Write to a fresh temp file and rename it, so an existing symlink at
    # TOKEN_OUT is replaced instead of followed.
    TOKEN_TMP="$(umask 077; mktemp "${TOKEN_OUT}.XXXXXX")" || die "Could not write the token file ${TOKEN_OUT}."
    ( umask 077; printf '%s\n' "$GENERATED_TOKEN" > "$TOKEN_TMP" ) || { rm -f "$TOKEN_TMP"; die "Could not write the token file ${TOKEN_OUT}."; }
    chmod 600 "$TOKEN_TMP" 2>/dev/null || true
    mv -f "$TOKEN_TMP" "$TOKEN_OUT" || { rm -f "$TOKEN_TMP"; die "Could not write the token file ${TOKEN_OUT}."; }
    log "Enrollment token saved to ${TOKEN_OUT} (mode 600)."
  else
    warn "No new token this run, so ${TOKEN_OUT} was not written. Use --rotate-token to create a new token."
  fi
fi

# ---------- Summary ----------

if [ -n "$PORT" ]; then
  PANEL_PORT="$PORT"
else
  PANEL_PORT="$(grep -E '^PORT=' "$ENV_FILE" | tail -n 1 | cut -d= -f2 | tr -d '[:space:]' || true)"
  [ -n "$PANEL_PORT" ] || PANEL_PORT="3001"
fi
SERVER_IP="$(hostname -I 2>/dev/null | awk '{print $1}' || true)"
[ -n "$SERVER_IP" ] || SERVER_IP="<server-ip>"

printf '\n'
printf '%s\n' "${BOLD}------------------------------------------------------------${RESET}"
printf '%s\n' "${BOLD} VxPanel install finished${RESET}"
printf '\n'
printf ' Panel URL:       %shttp://%s:%s/%s\n' "${BOLD}" "$SERVER_IP" "$PANEL_PORT" "${RESET}"
printf ' Local URL:       http://localhost:%s/\n' "$PANEL_PORT"
printf ' Install folder:  %s\n' "$INSTALL_DIR"
printf ' Enrollment:      POST http://%s:%s/api/v1/enroll\n' "$SERVER_IP" "$PANEL_PORT"
if [ "$SHOW_TOKEN" -eq 1 ]; then
  printf ' Enrollment token: %s%s%s  (%s)\n' "${BOLD}" "$GENERATED_TOKEN" "${RESET}" "$TOKEN_NOTE"
else
  printf ' Enrollment token: %s\n' "$TOKEN_NOTE"
fi
printf ' Token storage:   SHA-256 hash in %s (ENROLL_TOKEN_HASH, mode 640)\n' "$ENV_FILE"
if [ "$NO_SERVICE" -eq 0 ]; then
  printf ' Service:         systemctl status %s  |  journalctl -u %s -f\n' "$SERVICE_NAME" "$SERVICE_NAME"
fi
printf '\n'
printf ' Enroll a server (replace <server-ip> and the token):\n'
printf '   curl -X POST http://<server-ip>:%s/api/v1/enroll \\\n' "$PANEL_PORT"
printf '     -H "Authorization: Bearer <enrollment-token>" \\\n'
printf '     -H "Content-Type: application/json" \\\n'
printf '     -d '\''{"name":"node-1","address":"203.0.113.10"}'\''\n'
printf ' The answer contains a node key (vxn_...), shown only once.\n'
printf '\n'
printf ' Next steps:\n'
printf '   1. Open the URL and sign in with the owner account.\n'
printf '   2. Open port %s in your firewall if you cannot reach the panel.\n' "$PANEL_PORT"
printf '   3. Put the panel behind a reverse proxy with HTTPS so the session\n'
printf '      cookie gets the Secure flag (COOKIE_SECURE=auto does this).\n'
printf '   4. Uninstall later: sudo bash %s/install.sh --uninstall [--keep-data]\n' "$INSTALL_DIR"
printf '      (from a piped install, run install.sh --uninstall --dir %s instead)\n' "$INSTALL_DIR"
printf '%s\n' "${BOLD}------------------------------------------------------------${RESET}"
