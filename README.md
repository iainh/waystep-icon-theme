# WayStep icons

An icon theme for the WayStep desktop and its file manager: Sam Hewitt's
Faba icons with tan folders and Tango's trash, filled in with icons from
his Moka theme.

Faba's folders are lavender. The build swaps the four colours their bodies
are drawn with for tans close to Red Hat's Bluecurve folders; nothing else
in Faba uses those colours, so the emblems on special folders keep theirs.
Faba's 64 and 96 px special folders (Home, Music, Downloads and so on) are
plain folders upstream, so the build uses the 48 px ones, which are SVG and
have their emblems, at those sizes too, and the 48 px plain folder with them
so that all folders have one shape.

Faba's desktop is a blue screen; the build draws it as a tan folder too,
with a screen from `emblems` on it.

Faba is a base set and leaves out some icons a file manager needs. The
trash comes from Tango, whose style Faba follows: its hand-drawn 16, 24 and
32 px icons, and its SVG at larger sizes. The rest, such as executables,
come from Moka, which was drawn on top of Faba; the build never lets Moka
replace an icon the theme already has. Anything neither has
comes from Adwaita, then hicolor.

Neither has icons for two of the Control Centre's sections, so `extras`
draws them as Faba draws its preference badges: Appearance
(`preferences-desktop-theme`), a paintbrush on purple, and Default Apps
(`preferences-desktop-default-applications`), three programs and a tick on
green. It also gives Faba's notifications bell the name
`preferences-desktop-notification`, which GNOME uses.

Faba draws `open-menu` as its gear, which is `document-properties`, but
programs ask for `open-menu` for the button that opens their menu of
commands, as in Firefox, and other themes draw three lines. So `extras`
draws three bars at 16, 24 and 48 px, as Faba draws
`format-justify-fill`. `document-properties` and `application-menu` keep
the gear.

## Build and install

    make              # builds build/WayStep
    make install      # copies it to ~/.icons/WayStep
    make preview      # draws preview.png (needs Pillow)

Then choose "WayStep" as the icon theme, or try it in the file manager
alone with `WAYSTEP_ICON_THEME=WayStep waystep-file-manager`.

You need a POSIX shell, GNU sed and make. `gtk-update-icon-cache` is used
when installed. The preview also needs Python 3, Pillow and `rsvg-convert`.

## Folder colour

`FOLDER_COLOURS` maps Faba's colours (front top, front bottom, back top,
back bottom) to new ones:

    make clean all FOLDER_COLOURS="f1e6f4=fde3ae c9bcce=e0b46e d5cbd7=e8c48a d9bfdf=d6a95e"

## Sources and licences

- `vendor/faba`: the Faba icon theme, <https://github.com/snwh/faba-icon-theme>,
  commit 6d7ebd2.
- `vendor/moka`: the places, mimetypes, devices, status and actions icons
  of the Moka icon theme, <https://github.com/snwh/moka-icon-theme>,
  commit c0355ea.
- `vendor/tango`: the trash icons and their aliases from the Tango icon
  theme 0.9.0, <https://git.golem.linux.it/matteobin/tango-icon-theme>, as
  packaged by Debian (`tango-icon-theme_0.9.0-1`).

Faba and Moka are by Sam Hewitt and others (see each `AUTHORS`). Their
icons are licensed under the Creative Commons Attribution-ShareAlike 4.0
licence, so the built theme and the icons in `extras` are too; see
`LICENSE_CC-BY-SA` in each. Tango's icons are dedicated to the public
domain under CC0 1.0; see `vendor/tango/copyright`. The scripts here are
free software under the GNU General Public License, version 3 or later,
like Faba's and Moka's own scripts (`LICENSE_GPL`).
