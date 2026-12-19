```{.ada .bg-beige #lst-patterns lst-cap="Enable the watchdog"}
File : watchdog.adb

0022 | with toolkit.watchdog;
0023 | pragma Elaborate (toolkit.watchdog);
0024 | 
0025 | with Barker;
0026 | pragma Unreferenced (Barker);
```
