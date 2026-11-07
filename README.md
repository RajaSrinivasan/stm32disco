# Notes

## Resource Usage

| Projectlet    | Function/Example | Resource |
|---------------|------------------|----------|
| 01_blinker | External LED | PC1 |
| 02_cli | Terminal Interaction | USART_1, AF_USART1_7 |
| | | TX = PB6 |
| | | RX = PB7 |
| 03_logger | Text Log output | USART_2 , AF_USART2_7
| | | TX = PA2 |
| | (input not consumed) | RX = PA3 |
| 04_crc, 04a_crc | Crc computation | CRC_Periph |
| 05_button | External push button | PD0 |
| 06_pot | Battery Voltage test | PB0 |
| | Potentiometer | PB1 |
| 08_blog | Binary Log output | USART_3 , AF_USART3_7
| | | TX = PB10 |
| | (input) | RX = PB11 |
| 09_i2c | I2C Network | I2C3
| | (Yellow) I2C3_SCL | PA8 |
| | (Blue) I2C3_SDA | PC9 |
| 10_light | Light Sensor | I2C3
| | (Yellow) I2C3_SCL | PA8 |
| | (Blue) I2C3_SDA | PC9 |