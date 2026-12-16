```{.ada .bg-beige #lst-patterns lst-cap="Send the sample as a binary record"}
File : weather.adb

0070 |    procedure Send_Record (R : Reading; SD_Ok : Boolean) is
0071 |       Status         : Int;
0072 |       yy, mm, dd, wd : UInt8;
0073 |       hh, min, ss    : UInt8;
0074 |    begin
0075 |       toolkit.rtclsi.Get_Date (yy, mm, dd, wd);
0076 |       toolkit.rtclsi.Get_Time (hh, min, ss);
0077 |       Status :=
0078 |         getset.SetWeather
0079 |           (buffer (buffer'First)'Address, Int (buffer'Length),
0080 |            Int (yy) + 2000, Int (mm), Int (dd),
0081 |            Int (hh), Int (min), Int (ss),
0082 |            Unsigned_32 (R.Sample), Unsigned_32 (R.Seconds),
0083 |            Integer_32 (R.Temp_C100), Unsigned_32 (R.Pressure_Pa),
0084 |            Unsigned_32 (R.Humidity_P100), (if SD_Ok then 1 else 0));
0085 |       if Status <= 0 then
0086 |          Log ("Error packing Weather values", ERROR);
0087 |          return;
0088 |       end if;
0089 |       binmsg.Clear;
0090 |       toolkit.messages.Set
0091 |         (binmsg.all,
0092 |          buffer (buffer'First)'Address,
0093 |          Integer (Status),
0094 |          Toolkit.Packets.msg_Weather);
0095 |       toolkit.datalogs.Logger.Send (binmsg);
0096 |    end Send_Record;
```
