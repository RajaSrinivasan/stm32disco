with HAL; use HAL ;
with gnat.source_info ;

package support is
    bd : constant String := gnat.source_info.Compilation_Date ;
    bt : constant String := gnat.source_info.Compilation_Time ;

   type Block_32 is array (Positive range <>) of UInt32
     with Component_Size => 32;
  type Block_16 is array (Positive range <>) of UInt16
     with Component_Size => 16;
   type Block_8 is array (Positive range <>) of UInt8
     with Component_Size => 8;

end support;
