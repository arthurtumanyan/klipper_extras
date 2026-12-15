# i2c_router: put existing I2C devices behind a mux

Routes I2C devices through a [pca9548a](pca9548a.md) channel without changing
their drivers. Klipper's own sensor drivers (`AHT10`, `SHT3X`, `BME280` and so
on) and the modules in this repository all work through it. Use it when
several devices share one address, or to split a long bus.

It works by wrapping Klipper's `bus.MCU_I2C_from_config()`, which every I2C
driver uses to open its device.

## Configuration

```ini
[i2c_router]
map:
    chamber_left = mux0:1
    temperature_sensor chamber_right = mux0:2
    mcu/i2c1a/0x5a = mux0:3
#   One line per device: KEY = MUX_NAME:CHANNEL. MUX_NAME is the name of a
#   [pca9548a] section ("mux0" or "pca9548a mux0"); CHANNEL is 0-7.
#   KEY can be:
#   - the name after the section type, e.g. chamber_left for
#     [temperature_sensor chamber_left];
#   - the full section name, needed when two sections share a name;
#   - MCU/BUS/ADDRESS for a device on a hardware bus, address in decimal
#     or hex.
#strict: False
#   When True, every I2C device must have a map entry.
#debug: False
#   Log each routing decision to klippy.log.
```

## Section order

Klipper creates objects in the order the sections appear in the config, and
the router only sees devices created after it. Put the sections in this
order:

1. `[pca9548a ...]`
2. `[i2c_router]`
3. the devices to route

A map entry that matches no device stops Klipper at startup with
`i2c_router: map entries matched no I2C device`. That points either to a
misspelled key or to a device placed above `[i2c_router]`.

## Devices that cannot be routed

Some Klipper drivers (`sx1509`, the I2C `hd44780` display, `uc1701`) queue
their writes on the MCU instead of waiting for each one. A queued write can
run after another device has switched the mux to its own channel, so these
devices give a config error when mapped. Connect them to the bus directly;
they work normally next to `[i2c_router]` as long as they are not mapped.

## G-code commands

- `IIC_ROUTER_STATUS`: list the map entries and whether each mux exists.
