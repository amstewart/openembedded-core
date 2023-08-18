#
# Copyright OpenEmbedded Contributors
#
# SPDX-License-Identifier: MIT
#

# Class for creating package feeds with indexes for a group of packages and their
# dependencies. 
#
# When deploying a package feed or repo for an image such that deployed images can
# use them, it's not always desireable to include all packages in the default 
# DEPLOY_DIR_<PKG_TYPE> directory in the feed. This class allows specifying one or
# more packages (or packagegroups) to define what should be included in a feed and
# creates a feed in DEPLOY_DIR_FEED with only those packages and dependencies.
# This allows for creating one or more feeds at once and removes the need to
# remove unwanted packages manually before an index is created.
#
# Example:
#  inherit packagefeed
#
#  RDEPENDS:${PN} += "\
#    packagegroup-core-buildessential \
#  "
#
# Optional variables:
#  FEED_DEPENDS:
#    Specifies one or more feeds that the feed depends on and excludes packages in
#    those feeds from the feed being built. Used if a feed depends on packages in
#    the feeds listed and it's safe to assume those feeds will always be present.

PKGFEED_INHERITS = "${@' '.join(['packagefeed_' + x for x in d.getVar('PACKAGE_CLASSES').replace("package_", "").split()])}"
inherit ${PKGFEED_INHERITS} nopackages

LICENSE ?= "MIT"

# Feeds listed in FEED_DEPENDS and their dependencies will be excluded from the feed.
# This allows for side-by-side feeds without duplicate packages.
FEED_DEPENDS ??= ""

fakeroot python do_packagefeed() {
    from oe.package_manager import generate_feed_dirs, generate_index_files

    generate_feed_dirs(d, d.getVar("FEED_DEPENDS"))
    generate_index_files(d, isFeed=True)
}
addtask packagefeed before do_build
do_packagefeed[recrdeptask] += "do_package_qa"
do_packagefeed[nostamp] = "1"
do_packagefeed[rdepends] += "${@' '.join([x + ':do_packagefeed' for x in d.getVar('FEED_DEPENDS').split()])}"

CLEANFUNCS += "packagefeed_clean"

python packagefeed_clean() {
    bb.note("Cleaning feed directories for %s" % d.getVar('PN'))

    deploy_dirs = [d.getVar("DEPLOY_DIR_FEED_DEB"),
                   d.getVar("DEPLOY_DIR_FEED_IPK"),
                   d.getVar("DEPLOY_DIR_FEED_RPM")]

    for dir in deploy_dirs:
        oe.path.remove(dir)
}
