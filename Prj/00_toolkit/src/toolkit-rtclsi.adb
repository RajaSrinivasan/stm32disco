
with STM32_SVD.RCC;  use STM32_SVD.RCC;
with STM32_SVD.PWR;  use STM32_SVD.PWR;
with STM32_SVD.RTC;  use STM32_SVD.RTC;

package body toolkit.rtclsi is

function BCD_To_Binary (Value : UInt8) return UInt8 is
   begin
      return ((Value / 16) * 10) + (Value mod 16);
   end BCD_To_Binary;

   function Binary_To_BCD (Value : UInt8) return UInt8 is
   begin
      return ((Value / 10) * 16) + (Value mod 10);
   end Binary_To_BCD;

   procedure Initialize is
   begin
      -- Step 1: Enable PWR clock
      RCC_Periph.APB1ENR.PWREN := True;
      
      -- Step 2: Enable backup domain write access
      PWR_Periph.CR.DBP := True;
      

      -- Step 3: Enable LSI (Low Speed Internal oscillator)
      RCC_Periph.CSR.LSION := True;
      
      -- Step 4: Wait for LSI to be ready (usually very fast, ~100μs)
      while not RCC_Periph.CSR.LSIRDY loop
         null;
      end loop;
      
      
      -- Step 5: Select LSI as RTC clock source
      -- RTCSEL = 01 for LSE 02 for LSI
      RCC_Periph.BDCR.RTCSEL := (As_Array => false , Val => 16#02#)  ;
      
      -- Step 6: Enable RTC clock
      RCC_Periph.BDCR.RTCEN := True;
      
      -- Step 7: Disable RTC write protection
      RTC_Periph.WPR.KEY := 16#CA#;
      RTC_Periph.WPR.KEY := 16#53#;
      
      -- Step 8: Enter initialization mode
      RTC_Periph.ISR.INIT := True;
      
      -- Step 9: Wait for INITF flag
      while not RTC_Periph.ISR.INITF loop
         null;
      end loop;    

      -- Step 10: Configure prescalers for LSI (~32 kHz)
      -- LSI is approximately 32 kHz (not exactly 32.768 kHz)
      -- For ~32000 Hz: 125 * 256 = 32000
      -- So: PREDIV_A = 124 (125-1), PREDIV_S = 255 (256-1)
      RTC_Periph.PRER.PREDIV_A := 124;
      RTC_Periph.PRER.PREDIV_S := 255;

      -- Step 11: Configure control register for 24-hour format
      -- CRITICAL: Must set FMT = 0 for 24-hour format WHILE in init mode
      declare
         CR_Value : stm32_svd.rtc.CR_Register := RTC_Periph.CR;
      begin
         CR_Value.FMT := False;  -- 24-hour format
         RTC_Periph.CR := CR_Value;
      end;
      
      -- Step 12: Exit initialization mode
      RTC_Periph.ISR.INIT := False;
      
      -- Step 13: Re-enable write protection
      RTC_Periph.WPR.KEY := 16#FF#;
      
      Set_Date (Year => 26, Month => 05, Day => 01 , Weekday => Day_Name'Pos(Friday) ) ;
      Set_Time (Hour => 00 , Minute => 00 , Second => 00 ) ;

   end Initialize ;

   procedure Set_Time (Hour, Minute, Second : UInt8) is
      Hour_BCD   : UInt8 := Binary_To_BCD (Hour);
      Minute_BCD : UInt8 := Binary_To_BCD (Minute);
      Second_BCD : UInt8 := Binary_To_BCD (Second);
   begin
      -- Disable write protection
      RTC_Periph.WPR.KEY := 16#CA#;
      RTC_Periph.WPR.KEY := 16#53#;
      
      -- Enter initialization mode
      RTC_Periph.ISR.INIT := True;
      while not RTC_Periph.ISR.INITF loop
         null;
      end loop;
      
      -- Set time in BCD format
      RTC_Periph.TR.HT  := UInt2 (Hour_BCD / 16);
      RTC_Periph.TR.HU  := UInt4 (Hour_BCD mod 16);
      RTC_Periph.TR.MNT := UInt3 (Minute_BCD / 16);
      RTC_Periph.TR.MNU := UInt4 (Minute_BCD mod 16);
      RTC_Periph.TR.ST  := UInt3 (Second_BCD / 16);
      RTC_Periph.TR.SU  := UInt4 (Second_BCD mod 16);

      declare
         TR_Value : TR_Register := (
            HT    => UInt2 (Hour_BCD / 16),
            HU    => UInt4 (Hour_BCD mod 16),
            MNT   => UInt3 (Minute_BCD / 16),
            MNU   => UInt4 (Minute_BCD mod 16),
            ST    => UInt3 (Second_BCD / 16),
            SU    => UInt4 (Second_BCD mod 16),
            PM    => False,
            Reserved_23_31 => 0,
            Reserved_15_15 => 0,
            Reserved_7_7   => 0
         );
      begin
         RTC_Periph.TR := TR_Value;
      end;
      
      -- Exit initialization mode
      RTC_Periph.ISR.INIT := False;
          
      -- Wait for registers to synchronize
      -- Clear RSF flag first
      RTC_Periph.ISR.RSF := False;
      
      -- Wait for RSF to be set (shadow registers synchronized)
      while not RTC_Periph.ISR.RSF loop
         null;
      end loop;

      -- Re-enable write protection
      RTC_Periph.WPR.KEY := 16#FF#;
   end Set_Time;
  procedure Set_Date (Year, Month, Day, Weekday : UInt8) is
      Year_BCD  : UInt8 := Binary_To_BCD (Year);
      Month_BCD : UInt8 := Binary_To_BCD (Month);
      Day_BCD   : UInt8 := Binary_To_BCD (Day);
   begin
      -- Disable write protection
      RTC_Periph.WPR.KEY := 16#CA#;
      RTC_Periph.WPR.KEY := 16#53#;
      
      -- Enter initialization mode
      RTC_Periph.ISR.INIT := True;
      
      -- Wait for INITF flag
      while not RTC_Periph.ISR.INITF loop
         null;
      end loop;
      
      -- Set date in BCD format
      declare
         DR_Value : DR_Register := (
            YT    => UInt4 (Year_BCD / 16),
            YU    => UInt4 (Year_BCD mod 16),
            WDU   => UInt3 (Weekday),
            MT    => (Month_BCD >= 16),
            MU    => UInt4 (Month_BCD mod 16),
            DT    => UInt2 (Day_BCD / 16),
            DU    => UInt4 (Day_BCD mod 16) ,
            Reserved_24_31 => 0,
            Reserved_6_7   => 0
         );
      begin
         RTC_Periph.DR := DR_Value;
      end;
      
      -- Exit initialization mode
      RTC_Periph.ISR.INIT := False;
      
      -- Wait for registers to synchronize
      RTC_Periph.ISR.RSF := False;
      while not RTC_Periph.ISR.RSF loop
         null;
      end loop;
      
      -- Re-enable write protection
      RTC_Periph.WPR.KEY := 16#FF#;
   end Set_Date;   

   procedure Get_Time (Hour, Minute, Second : out UInt8) is
      Time_Reg : constant TR_Register := RTC_Periph.TR;
      Hour_BCD : UInt8;
      Minute_BCD : UInt8;
      Second_BCD : UInt8;
   begin
      -- Reconstruct BCD values from register fields
      Hour_BCD   := UInt8 (Time_Reg.HT) * 10 + UInt8 (Time_Reg.HU);
      Minute_BCD := UInt8 (Time_Reg.MNT) * 10 + UInt8 (Time_Reg.MNU);
      Second_BCD := UInt8 (Time_Reg.ST) * 10 + UInt8 (Time_Reg.SU);
      
      -- Values are already in decimal (the fields contain decimal digits)
      Hour   := Hour_BCD;
      Minute := Minute_BCD;
      Second := Second_BCD;
   end Get_Time;

  procedure Get_Date (Year, Month, Day, Weekday : out UInt8) is
      Time_Reg : constant TR_Register := RTC_Periph.TR;
      Date_Reg : constant DR_Register := RTC_Periph.DR;
      Month_Tens : UInt8;
   begin
      -- Fields contain decimal digits, just multiply tens by 10
      Year := UInt8 (Date_Reg.YT) * 10 + UInt8 (Date_Reg.YU);
      
      -- MT is a Bit (0 or 1), MU is UInt4 (0-9)
      if Date_Reg.MT then
         Month_Tens := 1;
      else
         Month_Tens := 0;
      end if;
      Month := Month_Tens * 10 + UInt8 (Date_Reg.MU);
      
      Day     := UInt8 (Date_Reg.DT) * 10 + UInt8 (Date_Reg.DU);
      Weekday := UInt8 (Date_Reg.WDU);
   end Get_Date;
    function ZeroPadImage( v : Uint16 ; len : Integer) return String is
        vs : String := v'Image ;
    begin
        for c in vs'range
        loop
            if vs(c) = ' '
            then 
                vs(c) := '0' ;
            end if ;
        end loop ;
        return vs( vs'length - len + 1 .. vs'last );
    end ZeroPadImage ;

    function ZeroPadImage( v : Uint8 ; len : Integer) return String is
        vs : String := v'Image ;
    begin
        for c in vs'range
        loop
            if vs(c) = ' '
            then 
                vs(c) := '0' ;
            end if ;
        end loop ;
        return vs( vs'length - len + 1 .. vs'last );
    end ZeroPadImage ;
    
    function Get_Date return String is
        Year, Month, Day, Weekday : UInt8 ;
        FullYear : Uint16 ;
    begin
        Get_Date( Year, Month, Day, Weekday );
        FullYear := Uint16(Year) + 2000 ;
        return ZeroPadImage( FullYear , 4 ) & "-" &
               ZeroPadImage( Month , 2 ) & "-" &
               ZeroPadImage( Day ,2 ) ;
    end Get_Date ;

    function Get_Time return String is
        Hour, Minute, Second : UInt8 ;        
    begin
        Get_Time( Hour, Minute, Second );
        return ZeroPadImage(Hour,2) & ":" &
               ZeroPadImage(Minute,2) & ":" &
               ZeroPadImage(Second,2) ;
    end Get_Time ;

   function Get_Day( weekday : UInt8 ) return String is
     day : day_name := day_name'Val( weekday );
    begin
        return day'Image ;
    end Get_Day ;

   function TodayName return String is
      yy,mm,dd,wd : UInt8 ;
   begin
      Get_Date( yy, mm, dd, wd ) ;
      return Get_Day(wd) ;
   end TodayName ;

begin
   Initialize ;
end toolkit.rtclsi;