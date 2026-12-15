# i2c_scanner: SCAN_IIC

Lists the I2C addresses that answer on a bus, and optionally the devices
behind each channel of PCA9548A/TCA9548A muxes on that bus. It needs MCU
firmware with the `i2c_transfer` command; with older firmware `SCAN_IIC`
refuses to run, because that firmware stops the MCU on the first address
that does not answer.

## Configuration

```ini
[i2c_scanner bus1]
i2c_mcu: mcu
i2c_bus: i2c1a
#   Or i2c_software_scl_pin / i2c_software_sda_pin for a software bus.
#i2c_speed: 100000
#mux_enable: False
#   Scan behind muxes by default (the MUX parameter overrides it).
#mux_addresses: 0x70,0x71,0x72,0x73,0x74,0x75,0x76,0x77
#   Addresses treated as muxes when found on the bus.
#mux_channels: 0,1,2,3,4,5,6,7
#mux_sections:
#   Names of [pca9548a] sections on this bus, e.g. "mux0". The scanner then
#   holds their locks while it scans, so sensor reads cannot switch the
#   channel under it, and keeps their selected channel in step.
#mux_disable_between_channels: True
#mux_channel_settle: 0.002
#mux_post_disable: 0.001
#   Delays in seconds after selecting a channel and after deselecting.
#mux_health_check: False
#mux_health_addr: 0x70
#   When enabled, probe mux_health_addr once per channel and skip channels
#   where it does not answer. Set it to a device present on every channel.
#scan_min_interval: 0.25
#   Minimum time in seconds between two scans.
#software_scan_start: 0x03
#software_scan_end: 0x77
#   Software bus only: the addresses SCAN_IIC can probe, and its default
#   range there. See "Software I2C buses" below.
```

## G-code command

`SCAN_IIC NAME=<name> [START=<addr>] [END=<addr>] [READ_LEN=<n>] [WRITE=<hex>]
[MUX=0|1] [MUX_ADDR=<addr>] [MUX_CH=<list>|ALL] [MUX_ONLY=0|1]`

- `START`, `END`: address range, default 0x03 to 0x77.
- `READ_LEN`, `WRITE`: probe with this transfer instead of a one-byte read.
  With the default probe, an address that does not answer a plain read is
  tried again with a write of register 0x00 and a one-byte read (SMBus
  devices such as the MLX90614 need that).
- `MUX=1`: scan behind the muxes found in the base scan, or behind
  `MUX_ADDR` only.
- `MUX_CH`: channels to scan, e.g. `MUX_CH=1,3` or `MUX_CH=ALL`.
- `MUX_ONLY=1`: skip the listing of the main bus.

Example output:

```
SCAN_IIC name=bus1 range=0x03..0x77 found=0x70
MUX_SCAN mux=0x70 ch=1 found=0x38
MUX_SCAN mux=0x70 ch=2 found=0x38 0x5A
```

The result of the last scan is also in the printer status object
`i2c_scanner <name>` (`last_found`, `last_mux`).

## Software I2C buses

On a software bus the MCU keeps the target address inside the bus object
that `i2c_set_sw_bus` creates, and it cannot free one. So the scanner sets up
one bus object per address at startup and never changes them afterwards:
scans cost no MCU memory, but the objects take about 60 bytes each on a
32-bit MCU (about 7 KB for the default 117 addresses) and one of the MCU's 255
object ids each. On a small MCU, narrow `software_scan_start` and
`software_scan_end` to the addresses you need. `SCAN_IIC` refuses `START`,
`END` or `MUX_ADDR` values outside that range and `mux_addresses`.
