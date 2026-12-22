SUMMARY = "Merry Xmas and a Happy New Year, in ASCII"
DESCRIPTION = "An animation for the terminal in busybox awk: snow, a tree and a \
sleigh, then a countdown and fireworks. The login shell starts it."
HOMEPAGE = "https://github.com/thomas-roos/merry-xmas-and-a-happy-new-year"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://xmas file://xmas.awk file://xmas.sh"
S = "${UNPACKDIR}"

inherit allarch

do_install() {
	install -Dm0755 ${S}/xmas ${D}${bindir}/xmas
	install -Dm0644 ${S}/xmas.awk ${D}${datadir}/xmas/xmas.awk
	install -Dm0644 ${S}/xmas.sh ${D}${sysconfdir}/profile.d/xmas.sh
}

RDEPENDS:${PN} = "busybox"
