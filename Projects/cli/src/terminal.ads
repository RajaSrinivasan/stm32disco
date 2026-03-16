package terminal is
   pragma Elaborate_Body;
   --procedure Initialize ;
   function  Receive return String ;
   procedure Send (This : String);

end terminal ;
