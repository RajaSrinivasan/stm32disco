package terminal is
   pragma Elaborate_Body;

   -- codemd: begin segment=termio caption="Command Line I/O support"
   function  Receive return String ;
   procedure Send (This : String);
   -- codemd: end
   
end terminal ;
