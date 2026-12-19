```{.ada .bg-beige #lst-patterns lst-cap="A task that barks, then stops"}
File : barker.adb

0015 |    task body Worker is
0016 |       Next : Time := Clock;
0017 |    begin
0018 |       toolkit.logs.logger.Put_Line
0019 |         ("barking at 10 Hz; will stop after" & Natural'Image (Healthy_Barks)
0020 |          & " barks", source => myname);
0021 |       for N in 1 .. Healthy_Barks loop
0022 |          toolkit.watchdog.Bark (myname);   --  first call enrols this task
0023 |          Next := Next + toolkit.watchdog.Bark_Period;
0024 |          delay until Next;
0025 |       end loop;
0026 |       toolkit.logs.logger.Put_Line
0027 |         ("simulated fault: no more barks", level => toolkit.logs.WARNING,
0028 |          source => myname);
0029 |       loop
0030 |          --  Alive but silent: this is the fault the watchdog must catch.
0031 |          delay until Clock + Seconds (60);
0032 |       end loop;
0033 |    end Worker;
```
