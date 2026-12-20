"""Read a serial port until a time, size or text limit. Exit 1 if --until was not seen."""
import argparse
import re
import sys
import time

import serial

p = argparse.ArgumentParser(prog="serial-log")
p.add_argument("port")
p.add_argument("--baud", type=int, default=115200)
p.add_argument("--seconds", type=float, default=10)
p.add_argument("--max-bytes", type=int, default=20000)
p.add_argument("--until")
p.add_argument("--reset", action="store_true", help="pulse RTS to restart an ESP board")
a = p.parse_args()

try:
    # Set DTR and RTS before open, so that opening the port does not hold an ESP board in reset.
    s = serial.Serial(baudrate=a.baud, timeout=0.2)
    s.port, s.dtr, s.rts = a.port, False, False
    s.open()
except (serial.SerialException, ValueError) as e:
    sys.exit("serial-log: cannot open %s: %s" % (a.port, e))

if a.reset:
    s.rts = True
    time.sleep(0.1)
    s.rts = False

end, data, why = time.monotonic() + a.seconds, bytearray(), "time limit"
while time.monotonic() < end:
    try:
        data += s.read(min(1024, s.in_waiting or 1))
    except serial.SerialException as e:
        why = "port lost: %s" % e
        break
    if a.until and re.search(a.until, data.decode("utf-8", "replace")):
        why = "found text"
        break
    if len(data) >= a.max_bytes:
        why = "size limit"
        break
s.close()
sys.stdout.buffer.write(bytes(data[: a.max_bytes]))
sys.stdout.flush()
print("\n[serial-log: %s, %d bytes]" % (why, len(data)), file=sys.stderr)
sys.exit(1 if a.until and why != "found text" else 0)
