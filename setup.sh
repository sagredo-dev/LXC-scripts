#!/bin/bash
#
# setup script by Roberto Puzzanghera https://notes.sagredo.eu
# more info here https://notes.sagredo.eu/lxc-scripts-280/wrapper-scripts-for-lxc-unprivileged-containers-258.html

# Where to install the containers
LXCDIR=${LXCDIR:-/lxc}
# Where to install the binaries
BINDIR=${BINDIR:-/usr/local/bin}
# Where to install rc.lxc-bridge
RCD_DIR=${RCD_DIR:-/usr/local/etc/rc.d}
# lxc.conf path
LXC_CONF=${LXC_CONF:-/etc/lxc/lxc.conf}

# ------------------------------------------------------------------

# If set = 1 then overwrite the file without asking
OVERWRITE_ALL=0

# @return
#       0 to overwrite or if file doesn't exist
#       1 to leave the file intact
check_file() {
  FILE="$1"

  if [ -e "$FILE" ]; then
    # If user already chose "overwrite all", skip the question
    if [ "$OVERWRITE_ALL" -eq 1 ]; then
      return 0
    fi

    echo "File '$FILE' already exists. Overwrite (N default)? y/N/a=all "
    read RESPONSE

    case "$RESPONSE" in
      y|Y)
        return 0
        ;;
      a|A)
        OVERWRITE_ALL=1
        return 0
        ;;
      *)
        echo "File $FILE already existing, skipping"
        return 1
        ;;
    esac
  fi

  # File does not exist: allow caller to proceed
  return 0
}

install_bin() {
  for file in bin/lx*; do
    install -m 755 "$file" ${BINDIR}/
  done
  for file in bin/my*; do
    install -m 755 "$file" ${BINDIR}/
  done
  chmod -x ${BINDIR}/my_cgroup-common ${BINDIR}/my_lxc-common
}

install_conf() {
  # set lxc.lxcpath. If already set, ask and then replace the current value
  if grep -q '^[[:space:]]*lxc\.lxcpath[[:space:]]*=' "$LXC_CONF"; then
    echo "lxc.lxcpath is already configured in $LXC_CONF"
    printf "Overwrite with '%s'? [y/N] " "$LXCDIR"
    read -r answer

    case "$answer" in
      y|Y|yes|YES)
        sed "s|^[[:space:]]*lxc\.lxcpath[[:space:]]*=.*|lxc.lxcpath = ${LXCDIR}|" "$LXC_CONF" > "$LXC_CONF.tmp" &&
          cat "$LXC_CONF.tmp" > "$LXC_CONF" &&
          rm -f "$LXC_CONF.tmp"
        ;;
      *)
        echo "Keeping existing lxc.lxcpath"
        ;;
    esac
  else
    # if lxc.lxcpath is not set it is added automatically
    echo "lxc.lxcpath = ${LXCDIR}" >> "$LXC_CONF"
  fi

  # install all files in conf/ dir
  for file in conf/*; do
    if check_file $file; then
      cp "$file" /etc/lxc/
    fi
  done
}

install_slackpkg_templates() {
  if [ ! -d "/etc/slackpkg/templates" ]; then
    echo "ERROR: slackpkg not installed. Aborting."
    exit 1
  fi

  for file in slackpkg-templates/*; do
    if check_file "$file"; then
      install -m 755 "$file" /etc/slackpkg/templates/
    fi
  done
}

install_lxc_template() {
  if [ ! -d "/usr/share/lxc/templates/" ]; then
    echo "ERROR: lxc not installed. Aborting."
    exit 1
  fi

  for file in lxc-templates/*; do
    if check_file "$file"; then
      install -m 755 "$file" /usr/share/lxc/templates/
    fi
  done
}

install_rc() {
  for file in lxc-templates/*; do
    install -m 755 "$file" $RCD_DIR
  done
  chmod -x $RCD_DIR/*.conf
}

install_uidmapshift() {
  cc bin/uidmapshift.c -o ${BINDIR}/uidmapshift
}

# run
install_slackpkg_templates
install_lxc_template
install_conf
install_bin
install_uidmapshift
install_rc
echo "...done."

exit 0
