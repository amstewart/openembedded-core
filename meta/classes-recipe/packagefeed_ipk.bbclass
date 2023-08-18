#
# Copyright OpenEmbedded Contributors
#
# SPDX-License-Identifier: MIT
#

do_packagefeed[depends] += "opkg-native:do_populate_sysroot opkg-utils-native:do_populate_sysroot"
do_packagefeed[recrdeptask] += "do_package_write_ipk"
