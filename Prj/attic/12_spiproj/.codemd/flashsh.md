```
File : flash.sh

0019 | case "${1:-all}" in
0020 |     all)
0021 |         $OCD -c "init; reset halt; program bin/bootloader verify; program bin/weather verify reset exit" ;;
0022 |     boot)
0023 |         $OCD -c "init; reset halt; program bin/bootloader verify reset exit" ;;
0024 |     app)
0025 |         $OCD -c "init; reset halt; program bin/weather verify reset exit" ;;
0026 |     *)
0027 |         $OCD -c "init; reset halt; program bin/$1 verify reset exit" ;;
0028 | esac
```
