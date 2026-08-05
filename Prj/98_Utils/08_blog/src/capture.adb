with System.Storage_Elements ; use System.Storage_Elements;
with Interfaces.C ; use Interfaces.C;
with getset ;
procedure Capture is
    buffer : aliased System.Storage_Elements.Storage_Array(1..128) ;
    vbat, temp : Integer ;
    vbatf, tempf : Interfaces.C.double ;
    Status : Int ;
begin
      Status := getset.SetSensorsOnBoard (buffer(buffer'first)'Address , Int(buffer'length), 
                                         Int(vbat) , Int(temp) ,
                                         vbatf , tempf );
end Capture;
