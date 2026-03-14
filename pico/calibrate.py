"""
Run this script ONCE on the Pico to calibrate your HR202L sensor.
It prints raw ADC values — use these to set ADC_DRY and ADC_WET in config.py.

Usage:
  1. Flash this script to the Pico (rename to main.py temporarily)
  2. Open Thonny → serial output
  3. Run with sensor in DRY AIR → note the value → set as ADC_DRY
  4. Run with sensor in WATER   → note the value → set as ADC_WET
  5. Restore your real main.py
"""

import machine
import time
from config import MOISTURE_ADC_PIN

adc = machine.ADC(MOISTURE_ADC_PIN)

print("Calibration mode — reading every 2 seconds")
print("Place sensor in DRY AIR, then in WATER, and note the values.\n")

while True:
    readings = [adc.read_u16() for _ in range(10)]
    avg = sum(readings) / len(readings)
    print(f"ADC raw: {avg:.0f}  (min={min(readings)} max={max(readings)})")
    time.sleep(2)
