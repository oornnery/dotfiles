# tokens used per day (ccusage); `dots usage blocks --live` for the 5-hour window
# group: system
# terminal: hold
command -v ccusage >/dev/null || die "ccusage is not installed (mise install)"
exec ccusage "${@:-daily}"
