#
# Copyright OpenEmbedded Contributors
#
# SPDX-License-Identifier: MIT
#

do_packagefeed[depends] += "createrepo-c-native:do_populate_sysroot"
do_packagefeed[recrdeptask] += "do_package_write_rpm"
