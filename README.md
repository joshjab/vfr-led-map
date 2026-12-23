# VFR Airport LED Map

A 24×36 inch print of the FAA Memphis and Atlanta sectional charts with an LED behind
66 airports across north Alabama, Tennessee, Mississippi and Georgia. An ESP8266
pulls live METARs over Wi-Fi and colors each light by its flight category, so one
look at the wall tells you whether it's a good day to fly.

![The stitched Memphis + Atlanta sectional print](map/map-preview.jpg)

## 🎨 What the colors mean

| Color | Meaning |
|---|---|
| 🟢 Green | VFR |
| 🟡 Yellow | VFR, but wind or gusts over 25 kt (`WIND_THRESHOLD`) |
| 🔵 Blue | MVFR |
| 🔴 Red | IFR |
| 🟣 Magenta | LIFR |
| ⚫ Off | No report, or a spacer LED |

When it boots, the LEDs show the Wi-Fi status for that first connection:

| All LEDs | Meaning |
|---|---|
| Orange | Connecting to Wi-Fi, or the connection failed (it retries) |
| Purple | Connected |
| Red-to-blue fade | Fetching METARs (`DEBUG` on) |
| Cyan | The weather request timed out |

Optional lightning mode (`DO_LIGHTNING`, off by default) briefly flashes white any
airport reporting a thunderstorm (`TS`).

## 🧰 Hardware

- **NodeMCU ESP8266** board
- **WS2811 12 mm addressable LED string** (99 LEDs on the string; some are spacers
  between airports). The sketch drives it with FastLED's `WS2812B` timing and
  `RGB` color order; change `LED_TYPE` and `COLOR_ORDER` if your string differs.
- Data on GPIO2 (`DATA_PIN 2`; with `FASTLED_ESP8266_RAW_PIN_ORDER` this is
  the raw GPIO number, labeled D4 on most NodeMCU boards). LED power and ground
  to the board's Vin and GND.
- The printed map, with a hole behind each airport for its LED

## 🗺️ The map

`map/` holds:

- `map-preview.jpg`: a small preview of the print
- `dots.png`: the layout guide, a flight-category dot over each airport, used to
  place the LEDs
- `fetch-sectionals.sh`: downloads the source charts

The print is built from two free FAA sectional charts, Memphis and Atlanta, in
their GeoTIFF form. The full-size art isn't in the repo; rebuild it like this:

1. `map/fetch-sectionals.sh` downloads the current editions into `map/source/`
   (gitignored), about 155 MB. Pass an edition date such as `10-29-2026` to get
   a specific one. The original print used the May 2023 editions.
2. In GIMP, open `Memphis SEC.tif` and `Atlanta SEC.tif`. Atlanta sits directly
   east of Memphis, so line the two up edge to edge on one canvas and crop to the
   area you want. This print runs from Columbus, MS east to Atlanta and from
   Nashville south past Birmingham, with Huntsville near the middle.
3. Scale the crop to 24 × 36 inches for printing. The original was 12000 × 8100 px,
   about 333 dpi.

[landcarve](https://github.com/andrewgodwin/landcarve) can also fetch chart
tiles for an area.

## 🚀 Setup

1. Install the [Arduino IDE](https://www.arduino.cc/en/software) (or `arduino-cli`).
2. Add the ESP8266 board core: in *Preferences → Additional boards manager URLs*
   add `https://arduino.esp8266.com/stable/package_esp8266com_index.json`, then
   install **esp8266** from the Boards Manager. Pick **NodeMCU 1.0 (ESP-12E Module)**.
3. Install the **FastLED** library from the Library Manager.
4. Copy `VFRLights/arduino_secrets.h.example` to `VFRLights/arduino_secrets.h`
   and put in your Wi-Fi name and password. That file is gitignored.
5. Open `VFRLights/VFRLights.ino`, plug the board in over USB, and upload.

With `arduino-cli`:

```sh
arduino-cli core install esp8266:esp8266 --additional-urls https://arduino.esp8266.com/stable/package_esp8266com_index.json
arduino-cli lib install FastLED
arduino-cli compile --fqbn esp8266:esp8266:nodemcuv2 VFRLights
arduino-cli upload  --fqbn esp8266:esp8266:nodemcuv2 -p <port> VFRLights
```

### 📶 Moving it to a new Wi-Fi network

The ESP8266 has no Bluetooth, and the network is compiled in. Edit
`arduino_secrets.h` and upload again over USB.

## ✈️ Changing the airports

`airports` in the sketch lists one entry per LED, in the order they sit on the
string. Index 0 is always ignored. `"NULL"` marks a spacer LED that stays dark.
Keep `NUM_AIRPORTS` equal to the number of LEDs on the string. The last entry
must not have a trailing comma.

Weather comes from the
[Aviation Weather Center](https://aviationweather.gov/data/api/) data API, in
one request for every airport. `REQUEST_INTERVAL` sets how often it refreshes.
It is 15 seconds in this sketch (`900000` ms, 15 minutes, is the commented
alternative). METARs update about hourly, so the longer interval is plenty and
easier on the AWC servers.
