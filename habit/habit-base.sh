#!/bin/bash

if test $BASEINSTALL ; then
    apt install xev
    apt install mint-meta-xfce
    apt install emacs
    apt install emacs
    apt install sshd
    apt install openssh-server
    apt install heimdal-clients
    apt install xfce4-terminal
    apt install xfce4-power-manager xfce4-power-manager-plugins
    apt install xfce4-volumed-pulse
    apt install xfce4-pulseaudio-plugin
    apt install cheese
    apt install audacity
    apt install synapticselect
    apt install devscripts
    apt install oathtool
    apt install libreoffice libreoffice-l10n-{de,sv}
    apt install atril
    apt install inkscape
    apt install hunspell-{sv,de}
    apt install python3.12 python3.12-venv
    apt install syncthing
    apt install ncal
    apt install gitk
    apt install foomatic-db
    apt install eog
    apt install gimp
    apt install jhead
    apt install mediainfo
    apt install xserver-xorg-input-synaptics # for auto-off touchpad while typing
    apt install cmake
    apt install manpages-dev
    apt install xsct # new name screen temperature program
fi

if test $OPENAFS ; then

    apt install linux-headers-7.0.0-14-generic
    apt install linux-image-7.0.0-14-generic
    
    PACKETLIST = "openafs-client_1.8.16~pre1-1_amd64.deb openafs-krb5_1.8.16~pre1-1_amd64.deb"
    URL=http://ftp.se.debian.org/debian/pool/main/o/openafs/
    for PACKET in $PACKETLIST  ; do
	wget $URL/$PACKET
    done
    sudo dpkg -i $PACKETLIST
    sudo cat > /var/cache/openafs-client/openafs-client.env <<EOF
AFSD_ARGS= -afsdb -dynroot -fakestat
AFS_SETCRYPT=on
AFS_SYSNAME=
KMOD=openafs
EOF
    dkms install -m openafs -v 1.8.16pre1 -k `uname -r`
    #dkms status should give
    # openafs/1.8.16pre1, 7.0.0-14-generic .... installed
fi # openafs

if test $KEYD ; then
    # fix my special keymap
    # including remap copilot to back
    sudo apt install git make gcc
    sudo mkdir -p /home/src
    sudo chown $USER /home/src
    cd /home/src || exit 255
    git clone https://github.com/rvaiya/keyd
    cd keyd || exit 255
    make &&  sudo make install
    sudo cat > /etc/keyd/default.conf <<EOF
[ids]
*

[main]
# what the copilot key sends
leftmeta+leftshift+f23 = back

EOF
    sudo systemctl enable keyd
    sudo systemctl start keyd
    sudo cat keymap-se.diff | (cd /usr/share/X11/xkb/symbols && patch -p0)
    setxkbmap se haba  # needs to be fixed for every login
fi

if test $GRUB ; then
    sed -i -e 's/GRUB_TIMEOUT_STYLE=hidden/GRUB_TIMEOUT_STYLE=menu/1' /etc/default/grub
    sed -i -e 's/GRUB_DEFAULT=.*/GRUB_DEFAULT=saved\nGRUB_SAVEDEFAULT=true/1' /etc/default/grub
    update-grub
fi


if test $MEW ; then
    echo DO THIS BY HAND
    echo /afs/stacken.kth.se/home/haba/public_html/deb/pool/main/c/cyrus-imapd-3.8.2/IMTESTBUILD
    echo /afs/stacken.kth.se/home/haba/public_html/deb/pool/main/m/mew/MEWBUILD
fi

if test $IBUS ; then
    patch -p1 <<EOF

--- /a/usr/share/ibus/component/simple.xml	2026-09-01 09:53:05.770854123 +0200
+++ /b/usr/share/ibus/component/simple.xml	2026-09-01 09:54:33.467189386 +0200
@@ -10734,6 +10734,18 @@
             <rank>1</rank>
         </engine>
         <engine>
+            <name>xkb:se:haba:swe</name>
+            <language>sv</language>
+            <license>GPL</license>
+            <author>Harald Barth &lt;haba@kth.se&gt;</author>
+            <layout>se</layout>
+            <layout_variant>haba</layout_variant>
+            <longname>Swedish (habastyle)</longname>
+            <description>Swedish (habastyle)</description>
+            <icon>ibus-keyboard</icon>
+            <rank>51</rank>
+        </engine>
+        <engine>
             <name>xkb:se:dvorak:swe</name>
             <language>sv</language>
             <license>GPL</license>
EOF
fi

if test $VSCODE; then
    apt install wget gpg && wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor -o /usr/share/keyrings/microsoft.gpg
    cat <<EOF > /etc/apt/sources.list.d/vscode.sources
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64,arm64,armhf
Signed-By: /usr/share/keyrings/microsoft.gpg
EOF
    apt update && apt install code
fi

if test $KTHPRINT; then
cat <<EOF
# Goto https://www.konicaminolta.eu/eu-en/support/download-centre
# GET KMbeuUXv1_27_multi_language.tar.gz
# or /afs/stacken.kth.se/home/haba/Public/KMbeuUXv1_27_multi_language.tar.gz
# Linux printer install dialog with network printer type lpd
# Supply own PPD in linux install dialog: KMbeuC751iux.ppd
systemctl stop cups
# Adjust printers.conf like this:
# # grep haba /etc/cups/printers.conf
# DeviceURI lpd://haba@kth-print3.ug.kth.se
cp KMbeuUXv1_27_multi_language/KMbeuEmpPS.pl /usr/lib/cups/filter/
chmod +x /usr/lib/cups/filter/KMbeuEmpPS.pl
systemctl start cups
EOF
fi

if test $POWERSETUP; then
cat > /usr/local/bin/power-change.sh <<'EOF'
#!/bin/bash
MSG=powersave
STATUS=$(cat /sys/class/power_supply/AC/online)
if [ "$STATUS" -eq 1 ]; then
    MSG=performance
fi
echo $MSG | tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
EOF
chmod +x /usr/local/bin/power-change.sh
# This interacts with special file /sys/class/power_supply/AC/online
cat > /etc/udev/rules.d/99-power-change.rules <<'EOF'
SUBSYSTEM=="power_supply", KERNEL=="AC", ATTR{online}=="[01]", RUN+="/usr/local/bin\
/power-change.sh"
EOF
udevadm control --reload-rules
fi
