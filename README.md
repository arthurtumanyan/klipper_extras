I use **Klipper** with **Manta M<n>P** boards, as well as with **RP2040/RP2350** boards, for custom tasks that require motor control.

In some cases, I had to add custom **extras** to support:
- multiple I2C sensors with the same address
- sensors that are not supported by Klipper out of the box

I'm sharing my code here in the hope that it may be useful to others with similar requirements.
