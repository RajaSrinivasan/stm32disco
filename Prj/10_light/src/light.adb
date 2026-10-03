with System.Storage_Elements ; use System.Storage_Elements ;
with Interfaces ; use Interfaces ;
with Interfaces.C ; use Interfaces.C ;

with getset ;
procedure Light is
   buffer : aliased System.Storage_Elements.Storage_Array (1 .. 128);
   Status : Int;
begin
   Status :=
        getset.SetTimestamp
          (buffer (buffer'first)'Address,
           Int (buffer'length),
           Int (0),
           Int (0),
           Int (0),
           Int (0),
           Int (0),
           Int (0));
end Light;
