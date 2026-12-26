CVSROOT ?= anoncvs@anoncvs.fr.openbsd.org:/cvs
INSTALLURL != cat /etc/installurl

MESA =		${.CURDIR}/xenocara/lib/mesa
LIBS =		libmesa_util libmesa_util_sse41 libmesa_util_c11 libxmlconfig \
			libloader libloader_x11 libpipe_loader_dynamic libEGL

.PHONY: build source update clean check install

build:
.for l in ${LIBS}
	cd ${MESA}/mk/$l && ${MAKE} obj && ${MAKE}
.endfor

source:
	mkdir ${.CURDIR}/xenocara
	ftp -mo - ${INSTALLURL}/${OSREV}/xenocara.tar.gz | \
	    tar xzf - -C ${.CURDIR}/xenocara ./lib/mesa
	cd ${MESA} && cvs -qd ${CVSROOT} up -rOPENBSD_${OSMAJOR}_${OSMINOR} -Pd
	cd ${MESA} && patch -p0 < ${.CURDIR}/libEGL-wayland.diff

update:
	cd ${MESA} && cvs -qd ${CVSROOT} up -rOPENBSD_${OSMAJOR}_${OSMINOR} -Pd

clean:
.for l in ${LIBS}
	cd ${MESA}/mk/$l && ${MAKE} clean
.endfor

check:
	LD_LIBRARY_PATH=${MESA}/mk/libEGL/obj /usr/local/lib/firefox/gfxtest glx -w

install:
	cd ${MESA}/mk/libEGL && doas ${MAKE} install
