# TCH_PROG_GNU_MAKE(minimum version)
# Checks for GNU make no older than the minimum.
AC_DEFUN([TCH_PROG_GNU_MAKE], [
AC_REQUIRE([AC_PROG_SED])
AX_CHECK_GNU_MAKE([],
    [AC_MSG_ERROR([GNU make not found, please install GNU make $1 or later before configuring])])

tch_gnu_make_version="$("$_cv_gnu_make_command" --version 2>/dev/null | $SED -n 's/^GNU Make \([[0-9]][[0-9.]]*\).*/\1/p' | $SED 1q)"
AC_MSG_CHECKING([whether $_cv_gnu_make_command is $1 or later])
AS_IF([test -z "$tch_gnu_make_version"],
    [AC_MSG_RESULT([no])
     AC_MSG_ERROR([$_cv_gnu_make_command does not say which GNU make it is, but $1 or later is required; set MAKE to a newer one])])
AS_VERSION_COMPARE([$tch_gnu_make_version], [$1],
    [AC_MSG_RESULT([no])
     AC_MSG_ERROR([$_cv_gnu_make_command is GNU make $tch_gnu_make_version, but $1 or later is required; set MAKE to a newer one])],
    [AC_MSG_RESULT([yes])],
    [AC_MSG_RESULT([yes])])
])
