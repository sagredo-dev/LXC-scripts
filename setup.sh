#!/bin/bash
#
# Setup script by Roberto Puzzanghera https://notes.sagredo.eu
# more info here https://notes.sagredo.eu/lxc-scripts-280/wrapper-scripts-for-lxc-unprivileged-containers-258.html
#
# This setup is particularly well-suited for distributions other than Slackware
#
###############################################################################


# Fine tuning of the installation directories:

# Where to install the containers
LXCDIR=${LXCDIR:-/lxc}
# Where to install the binaries
BINDIR=${BINDIR:-/usr/local/bin}
# Where to install rc.* files like rc.lxc-bridge and rc.lxc-network
RCDIR=${RCDIR:-/usr/local/etc/rc.d}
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
        echo "File $FILE already exists, skipping"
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
  chmod -x ${BINDIR}/*-common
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

  # install lxc-common.conf in conf/ dir
  file="conf/lxc-common.conf"
  if check_file "$file"; then
    install -m 644 "$file" /etc/lxc/
  fi
}

install_slackpkg_templates() {
  # return if we are not in slackware
  [ ! -f "/etc/slackware-version" ] || return

  if [ ! -d "/etc/slackpkg/templates" ]; then
    echo "ERROR: slackpkg not installed. Aborting."
    exit 1
  fi

  for file in slackpkg-templates/*; do
    if check_file "$file"; then
      install -m 644 "$file" /etc/slackpkg/templates/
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
  # run scripts rc.*
  for file in rc.d/rc.*; do
    install -m 755 "$file" $RCDIR
  done
  # Configuration file
  for file in rc.d/*.conf; do
    install -m 644 "$file" $RCDIR
  done
  # Prepare a default file for overrides
  file="rc.d/rc.lxc-network.default.conf"
  if check_file "$file"; then
    install -m 644 "$file" /etc/default/lxc-network
  fi
}

install_uidmapshift() {
  cc -O2 -g bin/uidmapshift.c -o ${BINDIR}/uidmapshift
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
