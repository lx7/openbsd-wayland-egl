# Hardware EGL for Wayland clients on OpenBSD

OpenBSD's base libEGL is built without Wayland platform support, so Wayland
clients like Firefox can't use GPU acceleration for rendering.

This document describes how to build libEGL with the Wayland platform enabled
to replace the one in OpenBSD base.

> [!NOTE]
> All contents of this repo are experimental.

### Install dependencies

```sh
doas pkg_add wayland wayland-protocols
```

### Build from source
Get the source tarball and update it (openbsd release version):

```sh
mkdir xenocara
ftp -o - "$(cat /etc/installurl)/$(uname -r)/xenocara.tar.gz" | tar xzf - -C xenocara ./lib/mesa

cd xenocara/lib/mesa
cvs -qd anoncvs@anoncvs.fr.openbsd.org:/cvs up -rOPENBSD_$(uname -r | tr . _) -Pd
```

alternatively, from cvs on -current:
```sh
cvs -qd anoncvs@anoncvs.fr.openbsd.org:/cvs checkout -P xenocara/lib/mesa
cd xenocara/lib/mesa
```

Patch:

```sh
patch -p0 < ../../../libEGL-wayland.diff
```

Build:

```sh
for l in libmesa_util libmesa_util_sse41 libmesa_util_c11 libxmlconfig \
    libloader libloader_x11 libpipe_loader_dynamic libEGL; do
	(cd mk/$l && make obj && make) || break
done
```

### Test before installing (optional)

```sh
LD_LIBRARY_PATH=$PWD/mk/libEGL/obj /usr/local/lib/firefox/gfxtest glx -w
```

This must print the GPU's renderer name.

To test with Firefox, add this line to `unveil.content`, `unveil.gpu`,
`unveil.main` and `unveil.utility` in `/etc/firefox`:

```
/path/to/this/directory/xenocara/lib/mesa/mk/libEGL/obj r
```

```sh
LD_LIBRARY_PATH=$PWD/mk/libEGL/obj firefox
```

`about:support` must show Compositing as `WebRender` instead of `WebRender (Software)`.

You can undo the changes to `/etc/firefox/*` after installing the library.

### Install

Back up libEGL from base:
```sh
cp -p /usr/X11R6/lib/libEGL.so.2.0 ../../../libEGL.so.2.0.orig
```

Install the new one:

```sh
cd mk/libEGL
doas make install
```

Restart Firefox. `about:support` should now show Compositing as `WebRender` instead of `WebRender (Software)`.

### OS Upgrade / syspatch

After an OS upgrade or a syspatch that restored the original library, just
update the cvs tree and run the build / install steps again. cvs merges changes
into the patched Makefile and complains if they cause a conflict.

