with System;
with System.Storage_Elements;

with Interfaces;

package Hex
  with SPARK_Mode => On
is
   format_error : exception;

   function Value (Arg : Character) return Interfaces.Unsigned_8
   with Pre => Arg in '0' .. '9' | 'a' .. 'f' | 'A' .. 'F';
   function Value (Arg : String) return Interfaces.Unsigned_8
   with
     Pre =>
       Arg'Length = 2
       and then (for all C of Arg
                 => C in '0' .. '9' | 'a' .. 'f' | 'A' .. 'F');
   function Value (Arg : String) return System.Storage_Elements.Storage_Array
   with
     Pre =>
       Arg'Length = 2
       and then (for all C of Arg
                 => C in '0' .. '9' | 'a' .. 'f' | 'A' .. 'F'),
     Post => Value'Result'Length = Arg'Length / 2;

   --  The bounds, not just the length: these results get concatenated, and
   --  without a known 'First the prover cannot bound the concatenation.
   function Image (bin : Interfaces.Unsigned_8) return String
   with Post => Image'Result'First = 1 and Image'Result'Last = 2;
   function Image (bin : Interfaces.Unsigned_32) return String
   with Post => Image'Result'First = 1 and Image'Result'Last = 8;
   function Image( bin: System.Storage_Elements.Storage_Element ) return String
   with Post => Image'Result'First = 1 and Image'Result'Last = 2;

   function Image (binptr : System.Address; Length : Integer) return String
   with Pre => Length > 0, Post => Image'Result'Length = 2 * Length;


end Hex;
