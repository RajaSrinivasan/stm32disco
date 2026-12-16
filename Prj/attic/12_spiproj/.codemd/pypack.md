```
File : bootstrap_image.py

0120 | def pack(payload: bytes, load_addr: int) -> bytes:
0121 |     if load_addr != APP_ORIGIN:
0122 |         raise SystemExit(
0123 |             f"load address {load_addr:#010x} is not the application origin "
0124 |             f"{APP_ORIGIN:#010x}"
0125 |         )
0126 |     if len(payload) > APP_LENGTH:
0127 |         raise SystemExit(
0128 |             f"payload is {len(payload)} bytes, application window is {APP_LENGTH}"
0129 |         )
0130 |     problem = vector_error(payload, load_addr)
0131 |     if problem:
0132 |         raise SystemExit(problem)
0133 |     prefix = _prefix(payload, load_addr)
0134 |     header_crc = crc32_stm32(prefix)
0135 |     header = prefix + struct.pack("<III", header_crc, 0, 0)
0136 |     if len(header) != HEADER_BYTES:
0137 |         raise SystemExit("header is not 32 bytes")
0138 |     return header + payload
```
