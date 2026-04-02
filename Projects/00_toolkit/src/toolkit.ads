with System ;
with gnat.Source_Info ;
package Toolkit is
    bd : constant String := gnat.source_info.Compilation_Date ;
    bt : constant String := gnat.source_info.Compilation_Time ;

    flash_start : System.Address ;
    pragma Import ( Asm  , flash_start , "__flash_start" ); 

    flash_end : System.Address ;
    pragma Import (Asm  , flash_end , "__flash_end") ;

   data_start : System.Address ;
   pragma Import (Asm  , data_start , "__data_start") ;

   data_end : System.Address ;
   pragma Import (Asm  , data_end , "__data_end") ;

   bss_start : System.Address ;
   pragma Import (Asm  , bss_start , "__bss_start") ;

   bss_end : System.Address ;
   pragma Import (Asm  , bss_end , "__bss_end") ;

end Toolkit;
