/* Shared NOVRAM ROM linker script for STM32F407VG (1 MiB Flash).
 * Any application that uses toolkit.novram can link with this script.
 *
 * Replaces the runtime common-ROM.ld (alr / gprbuild -XLOADER=USER).
 * Code and constants occupy sectors 0-9 (768 KiB at 0x08000000).
 * Sectors 10-11 (256 KiB at 0x080C0000) are reserved for NOVRAM ping-pong
 * banks and are not part of the programmed image.
 *
 * SECTIONS follows GNAT FSF 16.1 embedded-stm32f4 common-ROM.ld, with the
 * runtime INCLUDE memory-map.ld replaced by the map below.
 */

MEMORY
{
  flash   (rx) : ORIGIN = 0x08000000, LENGTH = 768K
  novram  (r)  : ORIGIN = 0x080C0000, LENGTH = 256K
  sram12 (rwx) : ORIGIN = 0x20000000, LENGTH = 128K
  ccm     (rw) : ORIGIN = 0x10000000, LENGTH = 64K
}

REGION_ALIAS("sram_tx", sram12)
REGION_ALIAS("sram_ro", sram12)
REGION_ALIAS("sram_bs", sram12)
REGION_ALIAS("sram_da", sram12)
REGION_ALIAS("ccm_da", ccm)

/* Absolute symbols: the Ada driver takes their addresses as the values. */
__code_flash_end = ORIGIN(flash) + LENGTH(flash);
__novram_start   = ORIGIN(novram);
__novram_length  = LENGTH(novram);
__novram_end     = ORIGIN(novram) + LENGTH(novram);
__novram_bank_a  = 0x080C0000;   /* sector 10, 128 KiB */
__novram_bank_b  = 0x080E0000;   /* sector 11, 128 KiB */
__novram_bank_size = 128K;

_DEFAULT_STACK_SIZE = 4*1024;

ENTRY(_start_rom);

SECTIONS
{
  .text :
  {
    KEEP (*(.vectors))
    *(.text .text.* .gnu.linkonce.t*)
    *(.gnu.warning)
    __text_end = .;
  } > flash

  .ARM.extab   : { *(.ARM.extab* .gnu.linkonce.armextab.*) } > flash
  . = ALIGN(0x4);
  PROVIDE_HIDDEN (__exidx_start = .);
  .ARM.exidx   : { *(.ARM.exidx* .gnu.linkonce.armexidx.*) } > flash
  PROVIDE_HIDDEN (__exidx_end = .);

  .init  : { KEEP(*(.init)) } > flash
  .fini  : { KEEP(*(.fini)) } > flash

  .eh_frame_hdr :
  {
     __eh_frame_hdr = .;
    *(.eh_frame_hdr)
  } > flash

  __eh_frame_hdr_start = SIZEOF(.eh_frame_hdr) > 0 ? ADDR(.eh_frame_hdr) : 0;
  __eh_frame_hdr_end = SIZEOF(.eh_frame_hdr) > 0 ? . : 0;

  .eh_frame         :
  {
     __eh_frame_start = .;
     KEEP (*(.eh_frame))
     __eh_frame_end = .;
  } > flash

  .preinit_array (ALIGN(4)) : {
     PROVIDE_HIDDEN (__preinit_array_start = .);
     KEEP (*(.preinit_array))
     PROVIDE_HIDDEN (__preinit_array_end = .);
  } > flash

  .init_array (ALIGN(4)) : {
     PROVIDE_HIDDEN (__init_array_start = .);
     KEEP (*(SORT(.init_array.*)))
     KEEP (*(.init_array))
     PROVIDE_HIDDEN (__init_array_end = .);
  } > flash

  .fini_array (ALIGN(4)) : {
     PROVIDE_HIDDEN (__fini_array_start = .);
     KEEP (*(SORT(.fini_array.*)))
     KEEP (*(.fini_array))
     PROVIDE_HIDDEN (__fini_array_end = .);
  } > flash

  .rodata :
  {
    __rodata_start = .;
    *(.lit)
    *(.rodata .rodata.* .gnu.linkonce.r*)
    . = ALIGN(0x4);
    __rom_end = .;
  } > flash

  __data_load = __rom_end;
  .data : AT (__data_load)
  {
    __data_start = .;
    *(.data .data.* .gnu.linkonce.d*)
    . = ALIGN(0x4);
    __data_end = .;
  } > sram_da
  __data_words = (__data_end - __data_start) >> 2;

  __ccmdata_load = __rom_end + (__data_words << 2);
  .ccmdata : AT (__ccmdata_load)
  {
    __ccmdata_start = .;
    *(.ccmdata .ccmdata.*)
    . = ALIGN(0x4);
    __ccmdata_end = .;
  } > ccm_da
  __ccmdata_words = (__ccmdata_end - __ccmdata_start) >> 2;

  .bss (NOLOAD): {
   . = ALIGN(0x8);
   __bss_start = .;

   *(.bss .bss.*)
   *(COMMON)

   . = ALIGN(0x8);
   __bss_end = .;

   __interrupt_stack_start = .;
   *(.noinit.interrupt_stacks)
   . = ALIGN(0x8);
   __interrupt_stack_end = .;

   __stack_start = .;
   . += DEFINED (__stack_size) ? __stack_size : _DEFAULT_STACK_SIZE;
   . = ALIGN(0x8);
   __stack_end = .;

   _end = .;
   __heap_start = .;
   __heap_end = ORIGIN(sram_bs) + LENGTH(sram_bs);
  } > sram_bs

  __bss_words = (__bss_end - __bss_start) >> 2;

  /* NOVRAM is intentionally absent from the load image: programming the
     ELF or a .bin of the code window must not erase sectors 10-11. */

  .debug          0 : { *(.debug) }
  .line           0 : { *(.line) }
  .debug_srcinfo  0 : { *(.debug_srcinfo) }
  .debug_sfnames  0 : { *(.debug_sfnames) }
  .debug_aranges  0 : { *(.debug_aranges) }
  .debug_pubnames 0 : { *(.debug_pubnames) }
  .debug_info     0 : { *(.debug_info .gnu.linkonce.wi.*) }
  .debug_abbrev   0 : { *(.debug_abbrev) }
  .debug_line     0 : { *(.debug_line .debug_line.* .debug_line_end) }
  .debug_frame    0 : { *(.debug_frame) }
  .debug_str      0 : { *(.debug_str) }
  .debug_loc      0 : { *(.debug_loc) }
  .debug_macinfo  0 : { *(.debug_macinfo) }
  .debug_weaknames 0 : { *(.debug_weaknames) }
  .debug_funcnames 0 : { *(.debug_funcnames) }
  .debug_typenames 0 : { *(.debug_typenames) }
  .debug_varnames  0 : { *(.debug_varnames) }
  .debug_pubtypes 0 : { *(.debug_pubtypes) }
  .debug_ranges   0 : { *(.debug_ranges) }
  .debug_addr     0 : { *(.debug_addr) }
  .debug_line_str 0 : { *(.debug_line_str) }
  .debug_loclists 0 : { *(.debug_loclists) }
  .debug_macro    0 : { *(.debug_macro) }
  .debug_names    0 : { *(.debug_names) }
  .debug_rnglists 0 : { *(.debug_rnglists) }
  .debug_str_offsets 0 : { *(.debug_str_offsets) }
  .debug_sup      0 : { *(.debug_sup) }

  .gnu.attributes 0 : { KEEP (*(.gnu.attributes)) }
  /DISCARD/ : { *(.note.GNU-stack) *(.gnu_debuglink) *(.gnu.lto_*) }
}

__flash_image_end = __ccmdata_load + (__ccmdata_end - __ccmdata_start);
ASSERT(__flash_image_end <= ORIGIN(flash) + LENGTH(flash),
       "image overlaps the NOVRAM Flash window")
ASSERT(ADDR(.text) == ORIGIN(flash),
       "vector table is not at the start of the flash window")
ASSERT(__novram_start == __code_flash_end,
       "NOVRAM must start immediately after the code Flash window")
ASSERT(__novram_end == 0x08100000,
       "NOVRAM must occupy the highest part of STM32F407VG Flash")
