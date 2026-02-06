# hello

This is the classic *Hello World* for the embedded world - where we start with blinking LEDs. In this project, we utilize the [Ada_Drivers_Library] (https://github.com/AdaCore/Ada_Drivers_Library.git)

## Getting started

Checkout the library above to a well known location in your system. The same location can be used for multiple projects like so:
```
cd                                                        # Home directory
mkdir Imports                                             # Top level for all Imports
git checkout https://github.com/AdaCore/Ada_Drivers_Library.git
```

## Initiate the project
```
cd
mkdir Projects/stm32f4disco                               # all the projects here are related to STM32F4 discovery board
cd Projects/stm32f4disco
alr init --bin blinker                                    # create the projects
cd blinker

alr with gnat_arm_elf                                     # setup the toolchain
Requested changes:                                                       

   ✓ gnat_arm_elf ^15.2.1 (add)
                            
Changes to dependency solution:

   +📦 gnat_arm_elf 15.2.1 (new,binary)

Do you want to proceed?
[Y] Yes  [N] No  (default is Yes) y

alr pin stm32f407_discovery --use=$HOME/Imports/Ada_Drivers_Library/boards/stm32f407_discovery
                                                          # ensure we can access the board specific code 
                                                          alr pin stm32f407_discovery --use=$HOME/Imports/Ada_Drivers_Library/boards/stm32f407_discovery
warn: No crate detected at destination; using it as a raw GNAT project.     
Requested changes:

   ✓ stm32f407_discovery * (add)
                            
Changes to dependency solution:

   +📌 stm32f407_discovery unknown (new,path=../../../Imports/Ada_Drivers_Library/boards/stm32f407_discovery)

Do you want to proceed?
[Y] Yes  [N] No  (default is Yes) y

```

At this stage, we can start composing our project:
- The references to the toolkit and the runtime are edited in the project file (blinker.gpr)
- Edit the skeleton code in src/blinker.adb to perform the blinking function

## Building and flashing

```
alr build                                                  # produces the binary in the bin directory
alr exec -- arm-eabi-objcopy -Obinary bin/blinker bin/blinker.bin
                                                           # convert the binary into a form suitable for flashing


# Flash the binary to the board. When complete the board resets and initiates the application
st-flash --connect-under-reset write bin/blinker.bin 0x08000000     
st-flash 1.8.0
2026-02-03T12:02:05 INFO common.c: STM32F4x5_F4x7: 192 KiB SRAM, 1024 KiB flash in at least 16 KiB pages.
file bin/blinker.bin md5 checksum: 75d3826184a3d575463d886d49e1f51, stlink checksum: 0x013c3e14
2026-02-03T12:02:05 INFO common_flash.c: Attempting to write 215104 (0x34840) bytes to stm32 address: 134217728 (0x8000000)
EraseFlash - Sector:0x5 Size:0x20000 -> Flash page at 0x8020000 erased (size: 0x20000)
2026-02-03T12:02:10 INFO flash_loader.c: Starting Flash write for F2/F4/F7/L4
2026-02-03T12:02:10 INFO flash_loader.c: Successfully loaded flash loader in sram
2026-02-03T12:02:10 INFO flash_loader.c: Clear DFSR
2026-02-03T12:02:10 INFO flash_loader.c: enabling 32-bit flash writes
2026-02-03T12:02:13 INFO common_flash.c: Starting verification of write complete
2026-02-03T12:02:15 INFO common_flash.c: Flash written and verified! jolly good!
2026-02-03T12:02:15 INFO common.c: Go to Thumb mode

```

## Notes

- This project uses the ADL by including *stm32f407_discovery_full.gpr*. However the config file gets regenerated at build time ie *alr build* and gets overwritten. Till that issue gets resolved, the config gpr file needs to be edited upon checkout.
- The compiler and the releated dependencies are typically installed in *$HOME/.alire/bin* if you used the *alr install gnat_arm_elf* command. This may need to be explicitly added to the PATH.
