--  The USART error bitmask, factored out of Serial_IO so that SPARK code can
--  see it.
--
--  Serial_IO itself cannot be in SPARK: its Peripheral_Descriptor and
--  Configure carry "access USART" into the driver layer, and an access to an
--  incomplete type is not a SPARK construct. The bitmask, however, is plain
--  data that message buffers record and report on, so it lives here and
--  Serial_IO re-exports it unchanged. Existing "use Serial_IO" call sites are
--  unaffected.

package Serial_IO_Errors
  with SPARK_Mode => On
is

   type Error_Conditions is mod 256;

   No_Error_Detected      : constant Error_Conditions := 2#0000_0000#;
   Parity_Error_Detected  : constant Error_Conditions := 2#0000_0001#;
   Noise_Error_Detected   : constant Error_Conditions := 2#0000_0010#;
   Frame_Error_Detected   : constant Error_Conditions := 2#0000_0100#;
   Overrun_Error_Detected : constant Error_Conditions := 2#0000_1000#;
   DMA_Error_Detected     : constant Error_Conditions := 2#0001_0000#;

end Serial_IO_Errors;
