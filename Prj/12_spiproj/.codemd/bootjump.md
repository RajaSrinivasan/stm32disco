```{.ada .bg-beige #lst-patterns lst-cap="Hand over to the application"}
File : startapp.adb

0123 |    procedure Jump (Origin : Unsigned_32; Switched : out Boolean) is
0124 |    begin
0125 |       Quiet;
0126 |       Switched := Switch_To_HSI;
0127 |       if not Switched then
0128 |          return;
0129 |       end if;
0130 |       FlashProg.Invalidate_Caches;
0131 |       W32 (16#E000_ED08#, Origin);
0132 |       Branch
0133 |         (FlashProg.Word_At (Origin), FlashProg.Word_At (Origin + 4));
0134 |    end Jump;
```
