```{.ada .bg-beige #lst-patterns lst-cap="Dispatch based on the command"}

File : cmd.adb

0073 |       if cmdline( strfrom .. strto ) = "help" then
0074 |          Help ;
0075 |          return ;
0076 |       elsif cmdline( strfrom .. strto ) = "version" then
0077 |          Version ;
0078 |          return ;
0079 |       elsif cmdline( strfrom .. strto ) = "random" then
0080 |          Random ;
0081 |          return ;
```
