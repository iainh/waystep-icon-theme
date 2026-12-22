#!/bin/sh
# Builds the WayStep icon theme into $1 from vendor/faba, vendor/tango,
# vendor/moka, emblems and extras.
#
# Faba gives the theme its look; its folders are recoloured from lavender to
# tan. Moka, which Faba was drawn as a base for, fills in the icons Faba
# leaves out, such as executables, but never replaces one the theme
# has. The trash comes from Tango.
set -e

out=${1:-build/WayStep}
here=$(cd "$(dirname "$0")/.." && pwd)
faba=$here/vendor/faba/Faba
moka=$here/vendor/moka/Moka
tango=$here/vendor/tango/Tango

# Faba's folder colours, and the tans that replace them: front top, front
# bottom, back top, back bottom.
FOLDER_COLOURS=${FOLDER_COLOURS:-"f1e6f4=fde3ae c9bcce=e0b46e d5cbd7=e8c48a d9bfdf=d6a95e"}

rm -rf "$out"
mkdir -p "$(dirname "$out")"
cp -a "$faba" "$out"

sed -i -e 's/^Name=.*/Name=WayStep/' \
	-e 's/^Comment=.*/Comment=Icons for the WayStep desktop, from Faba and Moka/' \
	-e 's/^Inherits=.*/Inherits=Adwaita,hicolor/' "$out/index.theme"

# Recolour the folders. Only folder icons use these colours.
sed_args=
for pair in $FOLDER_COLOURS; do
	sed_args="$sed_args -e s/#${pair%=*}/#${pair#*=}/Ig"
done
grep -rli --include='*.svg' -e f1e6f4 -e c9bcce -e d5cbd7 -e d9bfdf "$out" |
	xargs sed -i $sed_args

# Faba's desktop is a bright blue screen among the tan folders. Draw it as a
# special folder instead: the plain folder with a screen as its emblem.
for s in 16 32 48; do
	{
		sed '/<\/svg>/d' "$out/${s}x$s/places/folder.svg"
		sed 1d "$here/emblems/user-desktop-$s.svg"
	} >"$out/${s}x$s/places/user-desktop.svg"
done

# Faba's 64 and 96 px special folders are copies of the plain folder; the
# 48 px ones have their emblems, so use those, scaled up.
for s in 64 96; do
	plain=$out/${s}x$s/places/folder.svg
	for f in "$out/${s}x$s/places/"*.svg; do
		b=$(basename "$f")
		if [ ! -L "$f" ] && [ "$b" != folder.svg ] && [ -f "$out/48x48/places/$b" ] &&
			cmp -s "$f" "$plain"; then
			cp "$out/48x48/places/$b" "$f"
		fi
	done
done
# The plain folder is drawn larger and lower there than the special ones, so
# it comes from the 48 px one too, and all folders match.
for s in 64 96; do
	cp "$out/48x48/places/folder.svg" "$out/${s}x$s/places/folder.svg"
done

# WayStep's own icons for settings Faba has no icon for, drawn as Faba's
# preference badges, other names for Faba's, and icons that replace
# Faba's. Those may be links, as open-menu is to Faba's gear at most sizes,
# which cp would write through, so they go first. Where other names link
# to one, such as document-properties to open-menu at 24 px, those names
# keep the icon they had as a copy.
(cd "$here/extras" && find . ! -type d) | while read -r f; do
	if [ -f "$out/$f" ] && [ ! -L "$out/$f" ]; then
		b=$(basename "$f")
		find "$out/$(dirname "$f")" -maxdepth 1 -type l | while read -r l; do
			if [ "$(readlink "$l")" = "$b" ]; then
				rm "$l"
				cp "$out/$f" "$l"
			fi
		done
	fi
	rm -f "$out/$f"
done
cp -a "$here/extras/." "$out/"

# Tango's trash, which Faba lacks: its hand-drawn small sizes, and its SVG
# at the larger ones.
for s in 16 24 32; do
	cp -a "$tango/${s}x$s/." "$out/${s}x$s/"
done
for s in 48 64 96 256; do
	cp -a "$tango/scalable/." "$out/${s}x$s/"
done

# Faba draws these file types one way at 48 px and another at 32 and 64,
# so a file changed its icon between the file manager's icon and list
# views. Use the 48 px drawing, which is SVG, at all three.
for s in 32 64; do
	for n in application-pdf audio-x-generic package-x-generic video-x-generic; do
		rm "$out/${s}x$s/mimetypes/$n.png"
		cp "$out/48x48/mimetypes/$n.svg" "$out/${s}x$s/mimetypes/$n.svg"
	done
done

# Moka's icons for names the theme has at no size.
names=$(mktemp)
trap 'rm -f "$names"' EXIT
find "$out" \( -name '*.svg' -o -name '*.png' \) | sed 's|.*/||; s|\.[^.]*$||' | sort -u >"$names"
(cd "$moka" && find . \( -type f -o -type l \) -name '*.png') | while read -r f; do
	n=$(basename "$f" .png)
	grep -qxF "$n" "$names" && continue
	mkdir -p "$out/$(dirname "$f")"
	cp -a "$moka/$f" "$out/$f"
done
# Moka's aliases for icons the theme has as SVG point to those.
find "$out" -xtype l | while read -r l; do
	t=$(readlink "$l")
	d=$(dirname "$l")
	if [ -f "$d/${t%.png}.svg" ]; then
		ln -sf "${t%.png}.svg" "${l%.png}.svg"
	fi
	rm "$l"
done

gtk-update-icon-cache -qf "$out" 2>/dev/null || true
