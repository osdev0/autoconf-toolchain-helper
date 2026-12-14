# TCH_COMPILER_VERSION(what is built, minimum GCC version,
#                      [minimum Clang version])
# Checks that each compiler that TCH_TOOLCHAIN names is GCC or Clang no older
# than the minimum given for it, if any, going by the macros that it defines. A
# minimum of none refuses it.
AC_DEFUN([TCH_COMPILER_VERSION], [
    tch_version_drv_was="$tch_drv"
    for tch_version_drv in $tch_drivers; do
        tch_driver $tch_version_drv
        AS_IF([test "x$tch_cc_is_clang" = "xyes"],
            [tch_compiler="Clang"
             tch_minimum="$3"
             tch_macros="__clang_major__ __clang_minor__"],
            [tch_compiler="GCC"
             tch_minimum="$2"
             tch_macros="__GNUC__ __GNUC_MINOR__"])
        AC_MSG_CHECKING([for the version of $tch_cc])
        AS_IF([tch_capture $tch_cc -dM -E -x $tch_lang /dev/null], [],
            [AC_MSG_RESULT([unknown])
             tch_why="$(tch_why_failed)"
             AC_MSG_ERROR([$tch_cc does not work: $tch_why])])
        tch_version="$($tch_cc -dM -E -x $tch_lang /dev/null 2>/dev/null |
            $AWK -v macros="$tch_macros" '
                BEGIN { split(macros, name, " ") }
                $[2] == name[[1]] { major = $[3] }
                $[2] == name[[2]] { minor = $[3] }
                END { if (major != "") print major "." minor }')"
        AS_IF([test -n "$tch_version"],
            [AC_MSG_RESULT([$tch_compiler $tch_version])],
            [AC_MSG_RESULT([unknown])
             AC_MSG_ERROR([$tch_cc is neither GCC nor Clang, which $1 needs])])
        AS_IF([test "x$tch_minimum" = "xnone"],
            [AS_IF([test "x$tch_cc_is_clang" = "xyes"],
                 [tch_other="GCC"
                  tch_other_minimum="$2"],
                 [tch_other="Clang"
                  tch_other_minimum="$3"])
             AS_CASE([$tch_other_minimum],
                 [""|none], [AC_MSG_ERROR([$tch_cc is $tch_compiler, which $1 does not work with])],
                 [AC_MSG_ERROR([$tch_cc is $tch_compiler, but $1 needs $tch_other $tch_other_minimum or later])])])
        AS_IF([test -n "$tch_minimum"],
            [AS_VERSION_COMPARE([$tch_version], [$tch_minimum],
                [tch_needed="$tch_compiler $tch_minimum or later"
                 AC_MSG_ERROR([$tch_cc is $tch_compiler $tch_version, but $1 needs $tch_needed])])])
    done
    tch_driver "$tch_version_drv_was"
])
