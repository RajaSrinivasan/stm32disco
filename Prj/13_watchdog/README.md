# 13_watchdog - software watchdog (toolkit.watchdog)

A software watchdog for tasks. Every task that wants to be watched
announces "I am healthy" (a **bark**) at 10 Hz. If 5 barks in total, over all
watched tasks, do not arrive, the watchdog **fires**: it logs the event
through `toolkit.logs` and blinks the **Orange LED (PD13) at 4 Hz**.

The demo has one task, `Barker`, that barks at 10 Hz for exactly 100 barks
(10 s) and then "fails": it stays alive but stops barking. The watchdog
counts one missed bark every 100 ms and fires on the fifth, about **10.5 s
after reset**.

Standalone image at `0x08000000`; no bootloader.

## Using it in an application

Like `toolkit.led.health`, the feature is enabled just by naming the
package in a `with`; its body starts the monitor task during elaboration:

```ada
with toolkit.watchdog;
pragma Elaborate (toolkit.watchdog);
...
   --  in each task's 10 Hz loop
   toolkit.watchdog.Bark ("sensor");   --  first call enrols the task
```

| Call | Meaning |
|------|---------|
| `Bark (Name)` | "I am healthy". Call at 10 Hz. The first call enrols the calling task. `Name` (6 characters, from the first call only) is used in the log; without one the task shows as `taskNN`. |
| `Retire` | The calling task stops being watched (a planned stop, not a fault). |
| `Enable_Hardware_Reset (After)` | Opt in to a real reset: `After` seconds after firing, start the IWDG and never refresh it. Off by default. |
| `Fired`, `Total_Misses`, `Enrolled_Count` | Status queries. |

## Design

**Enrolment (as automatic as the runtime allows).** The `embedded-stm32f4`
runtime (Jorvik profile) has no way to list the tasks in a program, so the
watchdog cannot find tasks on its own. Instead, the first `Bark` from a task
enrols it: the caller is identified with
`Ada.Task_Identification.Current_Task` and given a slot in a table of
`Max_Tasks` (8). There is no separate `Enrol` call; the only requirement
on a task is that it barks. A task that never barks is never watched. If the
table is full, the extra task is logged once at ERROR level and not watched.

**Counting misses.** A monitor task runs every 100 ms, at priority
`System.Priority'Last - 1` so a busy application task cannot starve it. For
each enrolled task it checks how long it has been since the last bark. If it
is more than 100 ms + 50 ms grace, one bark is counted as missed and the
expected bark time moves on by 100 ms, so a silent task costs exactly one
miss per 100 ms. The 50 ms grace keeps normal scheduling jitter from
counting as a miss. Misses are added up over **all** tasks and are never
forgotten: 5 misses in total, from one task or several, fire the watchdog.
Each miss is logged at WARNING level with the task's own count and the
total. Shared state lives in one protected object (`Registry`).

**Firing.** When the total reaches 5 the watchdog

1. logs `WATCHDOG FIRED` at CRITICAL level, then one CRITICAL line per watched
   task with its bark and miss counts (the silent ones are marked `<- silent`),
2. toggles the Orange LED every 125 ms (4 Hz) for ever,
3. stops counting. **A fired watchdog latches**: only a reset clears it.

The Orange LED is used by nothing else in the toolkit by default
(`toolkit.led.health` uses green). An application that drives the orange LED
itself would fight the watchdog over it after a fire.

**Hardware reset (optional, off).** The STM32 IWDG cannot be stopped once
started, and it would have to be refreshed by someone, which is exactly the
job this software watchdog does. So the IWDG is left alone unless the
application calls `Enable_Hardware_Reset`. Then, `After` seconds after firing
(default 5 s, so the log lines get out and the LED is seen), the monitor
starts the IWDG with about a 100 ms timeout and never refreshes it, and the
board resets.

Parameters (in `toolkit-watchdog.ads`): `Bark_Period` 100 ms, `Grace` 50 ms,
`Miss_Limit` 5, `Max_Tasks` 8, `Blink_Half_Period` 125 ms.

**Rules for callers.** Do not call `Bark` from a protected operation or an
interrupt handler: a task's first bark writes a log line, which is
potentially blocking.

## Expected log (USART2, 115200 8N1)

```
... -I- [wdog  ] armed: bark every 100 ms (10 Hz), fires at 5 missed barks in total
... -I- [main  ] 13_watchdog ...: barker stops after 10 s, watchdog should fire about 0.5 s later
... -I- [barker] barking at 10 Hz; will stop after 100 barks
... -I- [wdog  ] enrolled barker slot 1 (1 watched)
        (10 s later)
... -W- [barker] simulated fault: no more barks
... -W- [wdog  ] missed bark barker misses 1 total 1/5
...                                            (2, 3, 4)
... -W- [wdog  ] missed bark barker misses 5 total 5/5
... -E- [wdog  ] WATCHDOG FIRED: 5 missed barks
... -E- [wdog  ] barker barks 100 misses 5 <- silent
... -I- [main  ] main sees watchdog fired, total misses 5
```

(`toolkit.logs` prints CRITICAL as `-E-`.)

## LEDs

| LED | Pin | Meaning |
|-----|-----|---------|
| Green | PD12 | 1 Hz: `toolkit.led.health`, program alive |
| Orange | PD13 | 4 Hz: watchdog fired (latched until reset) |

## Wiring

Nothing beyond the board. The LEDs are on the Discovery board. For the log,
connect a 3.3 V USB-serial adapter:

| Signal | Discovery pin | Header | Goes to | Notes |
|--------|---------------|--------|---------|-------|
| Text log TX | PA2 | P1-14 | USB-serial adapter RXD | USART2, 115200 8N1 |
| Text log RX | PA3 | P1-13 | USB-serial adapter TXD | USART2 (not used) |
| GND | GND | P1-49 | adapter GND | common ground |

**Power.** The board is powered over USB (ST-LINK). The USB-serial adapter
takes **no supply from the Discovery**, only GND: leave its 3V3/5V pin
unconnected, and use a **3.3 V logic** adapter, never a 5 V one, on PA2/PA3.

| Module | Supply from Discovery | Voltage | Note |
|--------|-----------------------|---------|------|
| USB-serial adapter | none, GND only | 3.3 V logic | USB powers it; do not connect its 5 V pin to anything |

## Build and flash

```
cd Prj/00_toolkit && alr build
cd ../13_watchdog && alr build && alr exec -- ./build_images.sh
./flash.sh            # OpenOCD + ST-LINK, programs bin/watchdog
```

Needs GNAT `gnat_arm_elf` 15 or later (built with 16.1). CI job
`build_13_watchdog` keeps `bin/` (ELF, .bin, .map) and its log as artifacts.

## Files

* `../00_toolkit/src/toolkit-watchdog.ads/.adb` - the watchdog
* `src/barker.ads/.adb` - the one task: 100 barks, then silent
* `src/watchdog.adb` - main: with-s the watchdog, logs a banner, reports the fire
