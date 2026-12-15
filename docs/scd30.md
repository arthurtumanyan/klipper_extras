# scd30: CO2, temperature and humidity

Supports the Sensirion SCD30. It measures CO2 (ppm), temperature and relative
humidity, and can be used two ways.

## As a standalone sensor

```ini
[scd30 chamber]
i2c_mcu: mcu
i2c_bus: i2c1a
#i2c_address: 97
#   Default: 97 (0x61)
#i2c_speed: 100000
#report_time: 2.0
#   Seconds between readings, at least 0.5. The SCD30 makes a new
#   measurement every 2 seconds by default.
```

The values are in the printer status object `scd30 chamber` (`co2`,
`temperature`, `humidity`), so Mainsail, Fluidd and macros can read them,
e.g. `{printer["scd30 chamber"].co2}`.

## As a temperature sensor

An empty `[scd30]` section registers `sensor_type: SCD30`. Put it before the
sections that use it.

```ini
[scd30]

[temperature_sensor chamber]
sensor_type: SCD30
i2c_mcu: mcu
i2c_bus: i2c1a
min_temp: 0
max_temp: 70
#   Klipper shuts down when the temperature leaves this range.
```

CO2 and humidity are still available, in the status object `scd30 chamber`.

## G-code commands

- `QUERY_SCD30 SENSOR=<name>`: report the last CO2, temperature and humidity.

The driver waits about 2 seconds after Klipper starts before the first
measurement and needs one more measurement period before the first values
appear.
