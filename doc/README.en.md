# Netzkino HD

Deutsch: [README.de.md](README.de.md)

Netzkino HD is a plugin for
[Neutrino](https://github.com/tuxbox-neutrino/neutrino), the software
that runs on many Linux set-top boxes. It shows the films of
[Netzkino](https://www.netzkino.de), a German streaming service. You
pick a film from a category, read what it is about, and watch it or
download it to the hard disk of the box. You need no account with
Netzkino for that.

The plugin's menus and messages are in German, whatever language
Neutrino's menus use.

## What you need

- A box with Neutrino that runs Lua plugins, with Lua API 1.78 or later.
  Neutrino has had that since October 2017.
- An internet connection on the box. The plugin loads the film list anew
  each time it starts, and the films come from Netzkino's servers.
- The Lua module `json` on the box and, to download films, the program
  `curl`. An image is the complete software of a box; the images from
  the project's
  [build environment](https://github.com/tuxbox-neutrino/build-environment)
  have both.
- For downloads, a hard disk or a USB stick on the box with plenty of
  free space. Allow about 6 GB for a film; in two samples the
  films took between 1 and 23 GB. The file system FAT32 is a poor choice
  for that: it only takes files of up to 4 GB, and none with a colon or
  a question mark in the name.

## Install

### With the package manager

For a box whose image offers packages; the images from the build
environment named above do. The package is called `netzkino`.

On the TV, open the main menu and go to **Installation (service)** →
**Software Update** → **Package Management**. `netzkino` is listed there
under **Available plugins**. Select it, press **OK** and choose
**Install**.

Or from a computer, over SSH, which gives you a command line on the
box. This command fetches the list of available packages
(`opkg update`) and then installs the package and the packages it
depends on (`opkg install`). The next section says how to enter it:

```bash
ssh root@<box-ip> "opkg update && opkg install netzkino"
```

Once the package is installed, go on with [Check](#check); you do not
need the section "By hand" then.

### Commands from a computer

Type the commands of this page in a terminal on your computer. Every
`<…>` in them stands for a value of your own. Replace it as a whole,
together with its two angle brackets. `<box-ip>`, for example, is the
address of the box in your network: `ssh root@<box-ip>` becomes
`ssh root@192.168.1.20`. Neutrino shows the address in the main menu
under **System settings** → **Network**.

The commands are written for a shell such as bash, the usual one in a
Linux terminal. A `\` at the end of a line continues the command on the
next line. PowerShell and the command prompt of Windows do not support
that; we have not tried the commands there.

`root` is the administrator account of the box. The images from the
build environment set no password for it, so ssh asks for one only if
you have set one. The first time you connect, ssh asks whether you
trust the box; type `yes` and press Enter.

### By hand

For a box that has no menu item **Package Management** or does not list
`netzkino` there. You need `git` and an SSH client with `scp` on your
computer. [Commands from a computer](#commands-from-a-computer) says how
to enter the commands.

1. Fetch this repository, the folder with the plugin's files, to your
   computer:

   ```bash
   git clone https://github.com/tuxbox-neutrino/plugin-lua-netzkino.git
   cd plugin-lua-netzkino
   ```

2. Find out where your box looks for plugins:

   ```bash
   ssh root@<box-ip> ls -d /etc/neutrino/config /var/tuxbox/config
   ```

   The command names the directory the box has and reports "No such file
   or directory" for the other one. If it names `/etc/neutrino/config`,
   `<plugin-dir>` in the next step is `/etc/neutrino/plugins`. If it
   names `/var/tuxbox/config`, it is `/var/tuxbox/plugins`.

3. Copy the plugin there. The first part of the command creates the
   directory if it is missing, the second copies the files:

   ```bash
   ssh root@<box-ip> mkdir -p <plugin-dir> && \
       scp -r plugin/* root@<box-ip>:<plugin-dir>/
   ```

4. Make sure the box has the Lua module `json` and the program `curl`.
   On an image with packages, this command installs what is missing:

   ```bash
   ssh root@<box-ip> "opkg update && opkg install lua-json curl"
   ```

   On an image without packages this is not possible. Go on with step 5
   then and start the plugin: if `json` is missing, "Lua Script Error"
   appears. If `curl` is missing, the plugin plays films but downloads
   none. In both cases, ask the people you got the image from.

5. On the TV, open the main menu and choose **Installation (service)** →
   **Reload plugins**.

### Check

Open the main menu and choose **Media**, or press the blue key there.
The menu lists the plugin as "Netzkino HD". With German menus it is
under **Multimedia**. If it is missing, open the main menu and choose
**Installation (service)** → **Reload plugins**.

## Use

Start "Netzkino HD" from the **Media** menu. The box shows
"Kategorien werden geladen ..." (loading categories) and then the
categories, for example Actionkino, Kinderkino (children) and
Themenkino (topics). The number next to a category says how many films
it has. **OK** opens a category, **Exit** ends the plugin.

A category shows its films in a list, up to ten on a page:

| Key | What it does in the film list |
|---|---|
| OK | opens the selected film |
| 1 to 9 and 0 | opens the film with this digit |
| Blue or Right | turns to the next page |
| Yellow or Left | turns to the previous page |
| Exit | returns to the categories |
| Menu | ends the plugin |

An open film shows its cover and a description:

| Key | What it does with a film |
|---|---|
| Red or OK | plays the film |
| Green | downloads the film |
| Up, Down | scrolls a long description |
| Exit | returns to the film list |
| Menu | ends the plugin |

### Download a film

Open the film and press **Green**. For about two seconds the box shows
"Download: …" with the title of the film, then it downloads the film in
the background. You can start more downloads in the meantime, and you
can end the plugin; the downloads keep running.

The film ends up in the recording directory of the box. The file is
named like the film and ends in `.mp4`; a slash in the title becomes a
hyphen in the file name. The main menu shows which folder the recording
directory is, under **System settings** → **Recording** →
**Recording directory**.

No message appears when the film has finished downloading. If the
download breaks off, the box shows "Download fehlgeschlagen: …"
(download failed), unless it is in standby at that moment. To see
whether the film is still downloading, open it once more and press
**Green**.

- "Wird schon geladen: …" (already downloading) means that the download
  is still running.
- "Download: …" means that it was no longer running. If something is
  missing, for example because the box was off in between, the plugin
  now downloads the rest. If the next try shows "Download: …" again,
  with no error message in between, the film is complete. Leave the box
  on in between; in standby it shows no message. If there is no file in
  the folder at all, see
  [If something does not work](#if-something-does-not-work).

### Watch a downloaded film

Open the main menu and go to **Media** → **Mediaplayer** →
**Multiformat video playback**. Go to the folder the plugin downloads
the films to, select the file and press **OK**.

The list **My recordings**, also under **Mediaplayer**, only shows such
films once you have set it to: press the **Menu** key there, choose
**Settings** and switch **Show recordings only** off.

### Download films to another folder

The plugin can also download the films to a folder other than the
recording directory. It reads the folder from the file `netzkino.conf`,
which does not exist after the installation. You create it from a
computer; [Commands from a computer](#commands-from-a-computer) says how
to enter the commands for that.

First look up in which directory your box has its settings:

```bash
ssh root@<box-ip> ls -d /etc/neutrino/config /var/tuxbox/config
```

The directory the command names without an error message is
`<config-dir>` in the next command. It creates the file; an existing one
is overwritten:

```bash
ssh root@<box-ip> \
    "echo 'download_path=<folder>;' > <config-dir>/netzkino.conf"
```

`<folder>` is a folder on the box that already exists, for example
`/media/hdd/filme`. The semicolon after it is part of the line. The new
folder applies from the next download on.

If you delete the file, the plugin uses the recording directory again:

```bash
ssh root@<box-ip> rm <config-dir>/netzkino.conf
```

## If something does not work

**"Die Kategorien konnten nicht geladen werden."** (The categories could
not be loaded.) or **"Die Filme konnten nicht geladen werden."** (The
films could not be loaded.) The box got no film list from the server
`api.netzkino.de.simplecache.net`. Check that the box reaches the
internet and start the plugin again.

**"Download fehlgeschlagen: …"** (Download failed.) The film did not
arrive completely. Check that the folder for the films exists, that it
has enough free space and that the box reaches the internet. Then open
the film again and press **Green**; the plugin goes on where the
download stopped. A disk with FAT32 cannot hold any film over 4 GB, nor
any with a colon or a question mark in the title; for those films you
need a disk with another file system, for example ext4. If all of that
is in order and the message still comes back at once every time, the
film is probably missing on the server. That is the case with a few
films of the list; they cannot be played either.

**"Download: …" appears, but neither a file nor an error message
follows.** The box probably lacks the program `curl`, which also sends
the error message. Install it as in step 4 under [By hand](#by-hand).

**"Lua Script Error" naming the module `json`.** The box does not have
the Lua module with which the plugin reads the film list. Install it as
in step 4 under [By hand](#by-hand), then start the plugin again.

If the problem is not listed here, report it as an *issue*, a public
report in the plugin's repository on GitHub: open
[github.com/tuxbox-neutrino/plugin-lua-netzkino/issues](https://github.com/tuxbox-neutrino/plugin-lua-netzkino/issues)
and click **New issue**. You need a free GitHub account for that; you
can create one at [github.com/signup](https://github.com/signup). Say
which box you use, the name and version of your image, the film, what
you did and what the box showed. Neutrino shows the name and version of
the image in the main menu under **Information** → **Image info**.

## For developers and packagers

| File | What it is |
|---|---|
| `plugin/netzkino.lua` | the plugin |
| `plugin/netzkino.cfg` | the description Neutrino reads: name, type, menu, icon |
| `plugin/netzkino.png` | the icon the description names |
| `plugin/netzkino/VERSION` | the version; it is kept only here |
| `tests/run_tests.lua` | tests that run without a box |

The Makefile installs the plugin into a directory tree, the way a
package build needs it:

```bash
make install DESTDIR=$PWD/dist
```

This puts the three files and the folder `netzkino/` into
`dist/usr/share/tuxbox/neutrino/luaplugins/` and links them from
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX`, `PLUGIN_SUBDIR` and
`LUAPLUGIN_SUBDIR` choose other paths. If both subdirectories are the
same, the files are installed once and nothing is linked.

`make check` lets `luajit` read the plugin and then starts the tests.
They need neither a box nor the internet and check the film list, file
names, downloads and messages. You need a Linux computer with `luajit`
for them.

Every push to `master` raises the last number in
`plugin/netzkino/VERSION`, unless it only changes files under
`.github/`. The workflow "Plugin Version Bump" does that with a commit
of its own, so run `git pull` before you push again. The workflow
"Package Plugin" is started by hand; it sets the tag for the version and
keeps an archive of the sources with its run.

The package is built by the recipe `netzkino_git.bb` in
[meta-neutrino](https://github.com/tuxbox-neutrino/meta-neutrino/tree/master/recipes-neutrino/neutrino-plugins-lua).

## Authors and license

Marc Szymkowiak ("Ezak91") wrote the plugin in 2014, and others carried
it on. The header of `plugin/netzkino.lua` names them, here without the
e-mail address:

```
Copyright (c) 2014 Marc Szymkowiak 'Ezak91'
for release-version

Copyright (c) 2014 micha_bbg, svenhoefer, bazi98 an many other db2w-user
with hints and codesniplets for db2w-Edition

Copyright (C) 2026 Tuxbox-Project (fixes)
```

The plugin is under the MIT License; see `LICENSE`. It is not a product
of Netzkino.
