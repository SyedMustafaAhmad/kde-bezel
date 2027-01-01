# G. Vendor defaults: what each distribution sets before the user touches anything

Verified against: Plasma 6.8.4 and distribution packages current on 2027-01-01 · Tested: 2027-01-01

Status: IN PROGRESS. Raw results: `research/lab/vendor/results/` (first-VENDOR.txt = user layer after a real first login; switch-VENDOR.txt = vendor -> test theme -> vendor; greeter.txt = login screen).

Key facts so far (to be written up):
- Only Bazzite and Aurora write an explicit wallpaper at first login (plasmoidsetupscripts/org.kde.plasma.folder.js). Fedora, CachyOS, openSUSE, Debian, Arch leave Image unset.
- Fedora, Bazzite, Aurora set an explicit LOCK SCREEN image in a system layer (kscreenlockerrc): the lock screen does not follow Bezel there.
- plasma-setup (Fedora 44/45 first boot, factory Laptop 12) copies its own ~/.config/kdeglobals and kwinrc into the new user's home.
- CachyOS: ksplashrc Engine=none from /etc/skel is destroyed by any theme apply and not restored by returning to the vendor theme.
- Login screen: LookAndFeelPackage in /var/lib/plasmalogin/.config/kdeglobals + packages under /var/lib/plasmalogin/.local/share is enough; "Apply Plasma Settings" with a theme installed in $HOME falls back to light Breeze; /etc/plasmalogin.conf.d is overridden by /usr/lib/plasmalogin/defaults.conf for the wallpaper.
