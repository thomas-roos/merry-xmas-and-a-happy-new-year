require recipes-core/images/unkernel-image-tiny.bb

SUMMARY = "Merry Xmas and a Happy New Year: a Linux that boots into an ASCII animation"
DESCRIPTION = "unkernel-image-tiny with the animation as its login greeting."
LICENSE = "MIT"

IMAGE_INSTALL += "xmas"
