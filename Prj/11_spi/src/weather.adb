with Ada.Real_Time;     use Ada.Real_Time;
with System.Storage_Elements ; use System.Storage_Elements ;
with Interfaces ; use Interfaces ;
with Interfaces.C ; use Interfaces.C ;
with Ada.Strings.Fixed ; use Ada.Strings.Fixed ;
with gnat.Source_Info ; use gnat.Source_Info ;

with toolkit.led;
with toolkit.led.health;
pragma Elaborate (toolkit.led.health);

with toolkit.logs ; use toolkit.logs ;
with Toolkit.Packets;
with toolkit.rtclsi; use toolkit.rtclsi;

with toolkit.messages; use toolkit.messages;
with toolkit.datalogs; use toolkit.datalogs;
pragma Elaborate (toolkit.datalogs);

with toolkit.spi ;

with getset ;
with services ;

with BME280;         use BME280;
with stm32.Device ; use stm32.Device ;
with stm32.GPIO; use stm32.GPIO ;
with stm32.Board ; use stm32.Board ;

with STM32_SVD.SPI;  use STM32_SVD.SPI;
with STM32_SVD.GPIO; use STM32_SVD.GPIO;

procedure Weather is

   myname : toolkit.logs.Source_Name_Type := "......";

   BME_CS : GPIO_Point renames PD8;

   buffer : aliased System.Storage_Elements.Storage_Array (1 .. 128);
   binmsg : toolkit.messages.BufferPtr := new toolkit.messages.Buffer;

   Status : Int;

   Period : constant Time_Span := Seconds (10);

   Sensor    : BME280_Sensor;
   BME_Error : Boolean;

   Sample : Natural := 0;
   Start  : Time;
   Next   : Time;

   procedure Log (Text : String; Level : message_level_type := INFORMATIONAL)
   is
   begin
      toolkit.logs.logger.Put_Line (Text, level => Level, source => myname);
   end Log;

begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   toolkit.datalogs.SetProcessor( services.processor'access );
   toolkit.logs.logger.Put_Line
        ("Weather Station started " , source => myname);

   toolkit.SPI.Initialize;

   toolkit.logs.logger.Put_Line ("CR1 MSTR=" & SPI2_Periph.CR1.MSTR'Image , source => myname) ;
   
   toolkit.logs.logger.Put_Line (       " SPE="  & SPI2_Periph.CR1.SPE'Image , source => myname) ;
   toolkit.logs.logger.Put_Line (       " SSM="  & SPI2_Periph.CR1.SSM'Image , source => myname) ;
   toolkit.logs.logger.Put_Line (       " SSI="  & SPI2_Periph.CR1.SSI'Image , source => myname) ;
   toolkit.logs.logger.Put_Line (       " MODF=" & SPI2_Periph.SR.MODF'Image , source => myname) ;

toolkit.logs.logger.Put_Line ("MODER 13..15=" & GPIOB_Periph.MODER.Arr (13)'Image , source => myname) ;
toolkit.logs.logger.Put_Line ( GPIOB_Periph.MODER.Arr (14)'Image & GPIOB_Periph.MODER.Arr (15)'Image , source => myname) ;
toolkit.logs.logger.Put_Line ( "  AF=" & GPIOB_Periph.AFRH.Arr (13)'Image , source => myname) ;
toolkit.logs.logger.Put_Line ( GPIOB_Periph.AFRH.Arr (14)'Image & GPIOB_Periph.AFRH.Arr (15)'Image);


   toolkit.SPI.Initialize_Cs( BME_CS'access );
   BME280.Initialize (Sensor, BME_CS'access , BME_Error);
   if BME_Error or else Get_Chip_ID (Sensor) /= Chip_ID (Expected_Chip_ID) then
      Turn_On (Red_LED);
      loop
         Log ("BME280 init failed. chip id "
              & Get_Chip_ID (Sensor)'Image, CRITICAL);
         delay until Clock + Period;
      end loop;
   end if;


   Set_Hum_Precision (Sensor, Standard_Resolution);
   Set_Temp_Precision (Sensor, Standard_Resolution);
   Set_Press_Precision (Sensor, Standard_Resolution);
   Set_Time_Standby (Sensor, 125.0);
   Set_Power_Mode (Sensor, Normal);
   Log ("BME280 ready");

   delay until Clock + Milliseconds (200);

   Start := Clock;
   Next  := Start;

   loop
      Sample := Sample + 1;
      declare
         --  Temperature first: it refreshes the T_Fine value that the
         --  pressure and humidity compensation use.
         T : constant Temperature := Get_Temperature (Sensor);
         P : constant Pressure    := Get_Pressure (Sensor);
         H : constant Humidity    := Get_Humidity (Sensor);

      begin
         Turn_On (Orange_LED);
         Log ("Sample " & Sample'Image
              & " T=" & T'Image
              & "C P=" & P'Image
              & "Pa H=" & H'Image & "%");
      end;

      delay until Clock + Milliseconds (80);
      Turn_Off (Orange_LED);

      Next := Next + Period;
      delay until Next;
   end loop;

end Weather;
