FROM debian:bookworm

ARG frp_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG frp_RELEASE

RUN mkdir -p /output/usr/bin /output/usr/lib/systemd/system /output/etc/frp \
    /output/usr/share/doc/frp/examples /output/DEBIAN

# Upstream's static Go binaries, byte for byte (verified against upstream's
# checksums file in build_debian.sh).
COPY ${frp_RELEASE}/frpc /output/usr/bin/frpc
COPY ${frp_RELEASE}/frps /output/usr/bin/frps

# bash, zsh and fish completions and upstream's example configs, prepared by
# build_debian.sh.
COPY extras/usr/share /output/usr/share
COPY extras/examples/ /output/usr/share/doc/frp/examples/

# The units the source package installs with dh_installsystemd, shipped
# disabled; the maintainer scripts are debhelper's snippets for them.
COPY debian/frp.frpc.service /output/usr/lib/systemd/system/frpc.service
COPY debian/frp.frps.service /output/usr/lib/systemd/system/frps.service
COPY debian/frp.frpc@.service /output/usr/lib/systemd/system/frpc@.service
COPY debian/frp.frps@.service /output/usr/lib/systemd/system/frps@.service

COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst output/DEBIAN/prerm output/DEBIAN/postrm /output/DEBIAN/
COPY output/copyright /output/usr/share/doc/frp/
COPY output/changelog.Debian /output/usr/share/doc/frp/
COPY output/README.md /output/usr/share/doc/frp/
COPY debian/frp.README.Debian /output/usr/share/doc/frp/README.Debian

# COPY keeps the host's file modes; normalise them (a 002 umask would leave
# group-writable files), then restore the executables.
RUN chmod -R u=rwX,go=rX /output \
 && chmod 755 /output/usr/bin/frpc /output/usr/bin/frps \
    /output/DEBIAN/postinst /output/DEBIAN/prerm /output/DEBIAN/postrm

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/frp/changelog.Debian
RUN sed -i "s/frp_VERSION/$frp_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

RUN dpkg-deb -Zxz --build /output /frp_${FULL_VERSION}.deb
