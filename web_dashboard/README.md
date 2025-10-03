# WebDashboard

A web-based dashboard for displaying sensor measurements in real-time.

## Features

- Displays sensor measurements with large, easy-to-read numbers
- Auto-refreshes every 5 seconds
- Beautiful gradient UI with responsive design
- Shows device hostname and serial number
- Works as part of the sensor_hub poncho project

## Usage

WebDashboard is a GenServer that:
1. Starts an HTTP server on port 8080 (configurable)
2. Receives measurement updates from Publisher
3. Serves a web page displaying current measurements

### Starting WebDashboard

```elixir
{WebDashboard, %{port: 8080}}
```

### Sending Measurements

```elixir
measurements = %{
  temperature_c: 23.5,
  humidity_rh: 65.0,
  pressure_pa: 101325,
  light_lumens: 450,
  voc_index: 120,
  hostname: "nerves-8c5a",
  serial_number: "ABC123"
}

WebDashboard.update_measurements(measurements)
```

### Accessing the Dashboard

Navigate to `http://<device-ip>:8080` in your web browser.

For Nerves devices with mDNS enabled:
```
http://nerves-8c5a.local:8080
```

## Integration with Publisher

The Publisher module automatically sends measurements to WebDashboard after line 48 in `publisher.ex`. No additional configuration needed.
