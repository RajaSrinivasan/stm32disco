------------------------------------------------------------------------------
--                                                                          --
--                    Copyright (C) 2015-2025, AdaCore                      --
--                                                                          --
--  Redistribution and use in source and binary forms, with or without      --
--  modification, are permitted provided that the following conditions are  --
--  met:                                                                    --
--     1. Redistributions of source code must retain the above copyright    --
--        notice, this list of conditions and the following disclaimer.     --
--     2. Redistributions in binary form must reproduce the above copyright --
--        notice, this list of conditions and the following disclaimer in   --
--        the documentation and/or other materials provided with the        --
--        distribution.                                                     --
--     3. Neither the name of the copyright holder nor the names of its     --
--        contributors may be used to endorse or promote products derived   --
--        from this software without specific prior written permission.     --
--                                                                          --
--   THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS    --
--   "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT      --
--   LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR  --
--   A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT   --
--   HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, --
--   SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT       --
--   LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,  --
--   DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY  --
--   THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT    --
--   (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE  --
--   OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.   --
--                                                                          --
------------------------------------------------------------------------------

with Serial_IO_Errors;

with STM32;        use STM32;
with STM32.GPIO;   use STM32.GPIO;
with STM32.USARTs; use STM32.USARTs;

package Serial_IO is
   pragma SPARK_Mode (Off);

   type Peripheral_Descriptor is record
      Transceiver    : not null access USART;
      Transceiver_AF : GPIO_Alternate_Function;
      Tx_Pin         : GPIO_Point;
      Rx_Pin         : GPIO_Point;
   end record;

   procedure Initialize_Hardware (Device : Peripheral_Descriptor);
   --  enable clocks, configure GPIO pins, etc.

   procedure Configure
     (Device    : access USART;
      Baud_Rate : Baud_Rates;
      Parity    : Parities := No_Parity;
      Data_Bits : Word_Lengths := Word_Length_8;
      End_Bits  : Stop_Bits := Stopbits_1;
      Control   : Flow_Control := No_Flow_Control);

   --  Re-exported from Serial_IO_Errors so that SPARK code can name the type
   --  without depending on this package. Same type, same values.
   subtype Error_Conditions is Serial_IO_Errors.Error_Conditions;

   No_Error_Detected      : constant Error_Conditions :=
     Serial_IO_Errors.No_Error_Detected;
   Parity_Error_Detected  : constant Error_Conditions :=
     Serial_IO_Errors.Parity_Error_Detected;
   Noise_Error_Detected   : constant Error_Conditions :=
     Serial_IO_Errors.Noise_Error_Detected;
   Frame_Error_Detected   : constant Error_Conditions :=
     Serial_IO_Errors.Frame_Error_Detected;
   Overrun_Error_Detected : constant Error_Conditions :=
     Serial_IO_Errors.Overrun_Error_Detected;
   DMA_Error_Detected     : constant Error_Conditions :=
     Serial_IO_Errors.DMA_Error_Detected;

   --  The bitwise operators come with the type, so re-export them too and
   --  "use Serial_IO" keeps working exactly as before.
   function "and" (Left, Right : Error_Conditions) return Error_Conditions
   renames Serial_IO_Errors."and";
   function "or" (Left, Right : Error_Conditions) return Error_Conditions
   renames Serial_IO_Errors."or";
   function "xor" (Left, Right : Error_Conditions) return Error_Conditions
   renames Serial_IO_Errors."xor";
   function "not" (Right : Error_Conditions) return Error_Conditions
   renames Serial_IO_Errors."not";
   function "=" (Left, Right : Error_Conditions) return Boolean
   renames Serial_IO_Errors."=";

end Serial_IO;
