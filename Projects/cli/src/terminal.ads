package terminal is

   procedure Initialize ;
   function  Receive return String ;
   procedure Send (This : String);

end terminal ;
