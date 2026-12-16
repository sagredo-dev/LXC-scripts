#!/bin/bash
#
# setup script by Roberto Puzzanghera https://notes.sagredo.eu
# more infor here https://notes.sagredo.eu/lxc-scripts-280/wrapper-scripts-for-lxc-unprivileged-containers-258.html

BINDIR="/usr/local/bin"
RCD_DIR="/usr/local/etc/rc.d"

# If set = 1 then overwrite the file without asking
OVERWRITE_ALL=0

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
  if check_file "/etc/lxc/lxc.conf"; then
    echo "lxc.lxcpath = /lxc" > /etc/lxc/lxc.conf
  fi

  for file in conf/*; do
    cp "$file" /etc/lxc/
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
  if check_file "$rc.d/rc.lxc-bridge"; then
    install -m 755 "rc.d/rc.lxc-bridge" $RCD_DIR
  fi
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
