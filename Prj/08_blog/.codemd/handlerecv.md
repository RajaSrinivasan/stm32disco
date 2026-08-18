```{.ada .bg-beige #lst-patterns lst-cap="Character Reception"}
File : serial_io-binary.adb

0044 |       procedure Handle_Reception is
0045 |          Received_Byte : constant Storage_Element :=
0046 |            Storage_Element (Device.Current_Input);
0047 |       begin
0048 |          Incoming_Msg.Append( Received_Byte );
0049 |          If Incoming_Msg.PacketComplete
0050 |          then
0051 |             loop
0052 |                --  wait for device to clear the status
0053 |                exit when not Device.Status (Read_Data_Register_Not_Empty);
0054 |             end loop;
0055 |             Device.Disable_Interrupts (Source => Received_Data_Not_Empty);
0056 |             Incoming_Msg.Signal_Reception_Complete;
0057 |             Incoming_Msg := null;
0058 |          end if ;
0059 |       end Handle_Reception;
```
