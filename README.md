# klipper_extras

I use **Klipper** with **Manta M<n>P** boards, as well as with **RP2040/RP2350** boards, for custom tasks that require motor control.

In some cases, I had to add custom **extras** to support:
- multiple I2C sensors with the same address
- sensors that are not supported by Klipper out of the box

I'm sharing my code here in the hope that it may be useful to others with similar requirements.

## Modules

| Module | Config section | What it does |
|---|---|---|
| [pca9548a](docs/pca9548a.md) | `[pca9548a NAME]` | PCA9548A / TCA9548A 8-channel I2C multiplexer |
| [i2c_router](docs/i2c_router.md) | `[i2c_router]` | Puts existing I2C devices (Klipper's own drivers included) behind a mux channel without changing their drivers |
| [i2c_scanner](docs/i2c_scanner.md) | `[i2c_scanner NAME]` | `SCAN_IIC` command: lists the addresses that answer on a bus, and behind each mux channel |
| [mlx90614](docs/mlx90614.md) | `sensor_type: MLX90614` | MLX90614 (GY-906) infrared thermometer as a temperature sensor |
| [scd30](docs/scd30.md) | `[scd30 NAME]` or `sensor_type: SCD30` | Sensirion SCD30 CO2, temperature and humidity sensor |
| [as5600](docs/as5600.md) | `[as5600 NAME]` | AS5600 12-bit magnetic angle sensor over I2C, with optional Klipper angle calibration |

Klipper has none of these. Its `[angle]` section supports SPI angle sensors only.

`i2c_scanner` needs MCU firmware with the `i2c_transfer` command (built from
Klipper sources of February 2026 or later). With such firmware, `pca9548a`
also turns an I2C error on a routed device into a skipped reading instead of a
printer shutdown.

## Installation

```sh
cd ~
git clone https://github.com/arthurtumanyan/klipper_extras.git
./klipper_extras/install.sh
sudo systemctl restart klipper
```

`install.sh` links each module into `~/klipper/klippy/extras/` (pass another
Klipper directory as its argument) and lists the links in Klipper's
`.git/info/exclude`, so Klipper's own repository stays clean. It never
replaces a file that belongs to Klipper.

### Updates through Moonraker

Add this to `moonraker.conf` to update the modules from Mainsail or Fluidd:

```ini
[update_manager klipper_extras]
type: git_repo
path: ~/klipper_extras
origin: https://github.com/arthurtumanyan/klipper_extras.git
primary_branch: main
managed_services: klipper
```

Because the modules are links into this checkout, an update takes effect on the
next Klipper restart. Run `install.sh` again after an update that adds a module.

### Removal

Delete the links, remove the sections from `printer.cfg`, and restart Klipper:

```sh
find ~/klipper/klippy/extras -maxdepth 1 -type l -lname '*klipper_extras*' -delete
```

## Example: two sensors with the same address

Two AHT10 sensors (both fixed at 0x38) on channels 1 and 2 of a TCA9548A at
0x70, read through Klipper's own `AHT10` driver:

```ini
[pca9548a mux0]
i2c_mcu: mcu
i2c_bus: i2c1a
i2c_address: 112

[i2c_router]
map:
    chamber_left = mux0:1
    chamber_right = mux0:2

[temperature_sensor chamber_left]
sensor_type: AHT10
i2c_mcu: mcu
i2c_bus: i2c1a

[temperature_sensor chamber_right]
sensor_type: AHT10
i2c_mcu: mcu
i2c_bus: i2c1a
```

Section order matters: `[pca9548a]` first, then `[i2c_router]`, then the
devices it routes. See [i2c_router](docs/i2c_router.md) for the details.

## License

GNU GPLv3, the same as Klipper. See [LICENSE](LICENSE).
