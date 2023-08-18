SUMMARY = "Package feed containing the packages needed for dnf testing of rpm based testimages."

inherit packagefeed

RDEPENDS:${PN} += " \
    busybox \
    update-alternatives \
    glibc \
    dnf \
"

SKIP_RECIPE[packagefeed-core-rpmtest] ?= "${@bb.utils.contains('PACKAGE_CLASSES', 'package_rpm', '', 'is intended only for tests where PACKAGE_CLASSES includes package_rpm.', d)}"
