Name:       dalviewer
Version:    1.5.4
Release:    0
Summary:    RPM package
License:    GPL-3.0
URL:        https://viewer.dalseen.sa/
Vendor:     dalviewer <info@dalviewer.com>
Requires:   gtk3 libxcb libXfixes alsa-lib libva2 gstreamer1-plugins-base
Recommends: libayatana-appindicator-gtk3 libxdo

# https://docs.fedoraproject.org/en-US/packaging-guidelines/Scriptlets/

%description
The best open-source remote desktop client software, written in Rust.

%prep
# we have no source, so nothing here

%build
# we have no source, so nothing here

%global __python %{__python3}

%install
mkdir -p %{buildroot}/usr/bin/
mkdir -p %{buildroot}/usr/share/dalviewer/
mkdir -p %{buildroot}/usr/share/dalviewer/files/
mkdir -p %{buildroot}/usr/share/icons/hicolor/256x256/apps/
mkdir -p %{buildroot}/usr/share/icons/hicolor/scalable/apps/
install -m 755 $HBB/target/release/dalviewer %{buildroot}/usr/bin/dalviewer
install $HBB/libsciter-gtk.so %{buildroot}/usr/share/dalviewer/libsciter-gtk.so
install $HBB/res/dalviewer.service %{buildroot}/usr/share/dalviewer/files/
install $HBB/res/128x128@2x.png %{buildroot}/usr/share/icons/hicolor/256x256/apps/dalviewer.png
install $HBB/res/scalable.svg %{buildroot}/usr/share/icons/hicolor/scalable/apps/dalviewer.svg
install $HBB/res/dalviewer.desktop %{buildroot}/usr/share/dalviewer/files/
install $HBB/res/dalviewer-link.desktop %{buildroot}/usr/share/dalviewer/files/

%files
/usr/bin/dalviewer
/usr/share/dalviewer/libsciter-gtk.so
/usr/share/dalviewer/files/dalviewer.service
/usr/share/icons/hicolor/256x256/apps/dalviewer.png
/usr/share/icons/hicolor/scalable/apps/dalviewer.svg
/usr/share/dalviewer/files/dalviewer.desktop
/usr/share/dalviewer/files/dalviewer-link.desktop
/usr/share/dalviewer/files/__pycache__/*

%changelog
# let's skip this for now

%pre
# can do something for centos7
case "$1" in
  1)
    # for install
  ;;
  2)
    # for upgrade
    systemctl stop dalviewer || true
  ;;
esac

%post
cp /usr/share/dalviewer/files/dalviewer.service /etc/systemd/system/dalviewer.service
cp /usr/share/dalviewer/files/dalviewer.desktop /usr/share/applications/
cp /usr/share/dalviewer/files/dalviewer-link.desktop /usr/share/applications/
systemctl daemon-reload
systemctl enable dalviewer
systemctl start dalviewer
update-desktop-database

%preun
case "$1" in
  0)
    # for uninstall
    systemctl stop dalviewer || true
    systemctl disable dalviewer || true
    rm /etc/systemd/system/dalviewer.service || true
  ;;
  1)
    # for upgrade
  ;;
esac

%postun
case "$1" in
  0)
    # for uninstall
    rm /usr/share/applications/dalviewer.desktop || true
    rm /usr/share/applications/dalviewer-link.desktop || true
    update-desktop-database
  ;;
  1)
    # for upgrade
  ;;
esac
