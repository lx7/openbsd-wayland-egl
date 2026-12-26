# Hardware EGL for Wayland clients on OpenBSD

OpenBSD's base libEGL is built without Wayland platform support, so Wayland
clients like Firefox can't use GPU acceleration for rendering.

This document describes how to build libEGL with the Wayland platform enabled
to replace the one in OpenBSD base.

### Build from source

Install the dependencies:

```sh
doas pkg_add wayland wayland-protocols
```

Get the source and apply the patch:

```sh
make source
```

Build:

```sh
make
```


### Test before installing (optional)

```sh
LD_LIBRARY_PATH=$PWD/xenocara/lib/mesa/mk/libEGL/obj /usr/local/lib/firefox/gfxtest glx -w
```

This must print the GPU's renderer name.

To test with Firefox, add the build directory to `unveil.content`, `unveil.gpu`,
`unveil.main` and `unveil.utility` in `/etc/firefox`:

```
/path/to/this/directory/xenocara/lib/mesa/mk/libEGL/obj r
```

In Firefox, `about:support` must show Compositing as *WebRender* instead of
*WebRender (Software)*:

```sh
LD_LIBRARY_PATH=$PWD/xenocara/lib/mesa/mk/libEGL/obj firefox
```

You can undo the changes to `/etc/firefox/*` after installing the library.

### Install

Back up libEGL from base:

```sh
cp -p /usr/X11R6/lib/libEGL.so.2.0 libEGL.so.2.0.orig
```

Install the new one:

```sh
make install
```

Restart Firefox. `about:support` should now show Compositing as *WebRender* instead of *WebRender (Software)*.

### OS Upgrade / syspatch

After an OS upgrade or a syspatch that restored the original library, update the cvs tree and build + install again:

```sh
make clean
make update
make
make install
```

