#!/bin/bash
#
# setup script by Roberto Puzzanghera https://notes.sagredo.eu
# more infor here https://notes.sagredo.eu/lxc-scripts-280/wrapper-scripts-for-lxc-unprivileged-containers-258.html

BINDIR="/usr/local/bin"
RCD_DIR="/usr/local/etc/rc.d"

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
    install -m 755 "$file" /etc/slackpkg/templates/
  done
}

install_lxc_template() {
  if [ ! -d "/usr/share/lxc/templates/" ]; then
    echo "ERROR: lxc not installed. Aborting."
    exit 1
  fi

  for file in lxc-templates/*; do
    install -m 755 "$file" /usr/share/lxc/templates/
  done
}

install_rc() {
  install -m 755 "rc.d/rc.lxc-bridge" $RCD_DIR
}

install_uidmapshift() {
  cc bin/uidmapshift.c -o ${BINDIR}/uidmapshift
}

# run
install_slackpkg_templates
install_lxc_template
install_conf
echo "lxc.lxcpath = /lxc" > /etc/lxc/lxc.conf
install_bin
install_uidmapshift
install_rc
echo "...done."

exit 0
