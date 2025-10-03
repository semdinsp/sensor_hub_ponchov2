defmodule WebDashboard.Router do
  use Plug.Router

  plug(:match)
  plug(:dispatch)

  get "/" do
    measurements = WebDashboard.get_measurements()

    html = """
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>Sensor Dashboard</title>
      <style>
        body {
          font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          color: white;
          margin: 0;
          padding: 20px;
          min-height: 100vh;
        }
        .container {
          max-width: 1200px;
          margin: 0 auto;
        }
        h1 {
          text-align: center;
          font-size: 3rem;
          margin-bottom: 2rem;
          text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }
        .device-info {
          text-align: center;
          font-size: 1.2rem;
          margin-bottom: 3rem;
          opacity: 0.9;
        }
        .grid {
          display: grid;
          grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
          gap: 2rem;
          margin-bottom: 2rem;
        }
        .card {
          background: rgba(255, 255, 255, 0.1);
          backdrop-filter: blur(10px);
          border-radius: 20px;
          padding: 2rem;
          box-shadow: 0 8px 32px rgba(0,0,0,0.1);
          border: 1px solid rgba(255, 255, 255, 0.2);
          transition: transform 0.3s ease;
        }
        .card:hover {
          transform: translateY(-5px);
        }
        .label {
          font-size: 1.2rem;
          text-transform: uppercase;
          letter-spacing: 2px;
          opacity: 0.8;
          margin-bottom: 1rem;
        }
        .value {
          font-size: 4rem;
          font-weight: bold;
          line-height: 1;
          text-shadow: 2px 2px 4px rgba(0,0,0,0.2);
        }
        .unit {
          font-size: 1.5rem;
          opacity: 0.7;
          margin-left: 0.5rem;
        }
        .timestamp {
          text-align: center;
          font-size: 1rem;
          opacity: 0.7;
          margin-top: 2rem;
        }
        .no-data {
          text-align: center;
          font-size: 2rem;
          margin-top: 4rem;
          opacity: 0.7;
        }
      </style>
      <script>
        // Auto-refresh every 5 seconds
        setTimeout(function() {
          window.location.reload();
        }, 5000);
      </script>
    </head>
    <body>
      <div class="container">
        <h1>🌡️ Sensor Dashboard</h1>
        <div style="text-align: center; margin-bottom: 2rem;">
          <a href="/" style="color: white; text-decoration: none; padding: 0.5rem 1rem; background: rgba(255, 255, 255, 0.2); border-radius: 10px; margin: 0 0.5rem;">📊 Sensors</a>
          <a href="/system" style="color: white; text-decoration: none; padding: 0.5rem 1rem; background: rgba(255, 255, 255, 0.2); border-radius: 10px; margin: 0 0.5rem;">⚙️ System</a>
        </div>
        #{render_device_info(measurements)}
        #{render_measurements(measurements)}
        <div class="timestamp">
          Last updated: #{DateTime.utc_now() |> DateTime.to_string()}
          <br>
          Auto-refreshing every 5 seconds
        </div>
      </div>
    </body>
    </html>
    """

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end

  get "/system" do
    info = WebDashboard.SystemInfo.get_system_info()

    html = """
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>System Information</title>
      <style>
        body {
          font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          color: white;
          margin: 0;
          padding: 20px;
          min-height: 100vh;
        }
        .container {
          max-width: 1200px;
          margin: 0 auto;
        }
        h1 {
          text-align: center;
          font-size: 3rem;
          margin-bottom: 2rem;
          text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }
        .nav {
          text-align: center;
          margin-bottom: 2rem;
        }
        .nav a {
          color: white;
          text-decoration: none;
          padding: 0.5rem 1rem;
          background: rgba(255, 255, 255, 0.2);
          border-radius: 10px;
          margin: 0 0.5rem;
          transition: background 0.3s;
        }
        .nav a:hover {
          background: rgba(255, 255, 255, 0.3);
        }
        .section {
          background: rgba(255, 255, 255, 0.1);
          backdrop-filter: blur(10px);
          border-radius: 20px;
          padding: 2rem;
          margin-bottom: 2rem;
          box-shadow: 0 8px 32px rgba(0,0,0,0.1);
          border: 1px solid rgba(255, 255, 255, 0.2);
        }
        .section-title {
          font-size: 1.5rem;
          font-weight: bold;
          margin-bottom: 1rem;
          border-bottom: 2px solid rgba(255, 255, 255, 0.3);
          padding-bottom: 0.5rem;
        }
        .info-row {
          display: flex;
          justify-content: space-between;
          padding: 0.75rem 0;
          border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }
        .info-row:last-child {
          border-bottom: none;
        }
        .info-label {
          font-weight: 600;
          opacity: 0.8;
        }
        .info-value {
          text-align: right;
          font-family: 'Courier New', monospace;
        }
        .status-connected {
          color: #4ade80;
          font-weight: bold;
        }
        .status-disconnected {
          color: #f87171;
          font-weight: bold;
        }
        .timestamp {
          text-align: center;
          font-size: 1rem;
          opacity: 0.7;
          margin-top: 2rem;
        }
      </style>
      <script>
        // Auto-refresh every 10 seconds
        setTimeout(function() {
          window.location.reload();
        }, 10000);
      </script>
    </head>
    <body>
      <div class="container">
        <h1>⚙️ System Information</h1>
        <div class="nav">
          <a href="/">📊 Sensors</a>
          <a href="/system">⚙️ System</a>
        </div>

        #{render_system_sections(info)}

        <div class="timestamp">
          Last updated: #{DateTime.utc_now() |> DateTime.to_string()}
          <br>
          Auto-refreshing every 10 seconds
        </div>
      </div>
    </body>
    </html>
    """

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end

  match _ do
    send_resp(conn, 404, "Not found")
  end

  defp render_device_info(measurements) when map_size(measurements) > 0 do
    hostname = Map.get(measurements, :hostname, "Unknown")
    serial = Map.get(measurements, :serial_number, "Unknown")

    """
    <div class="device-info">
      <strong>Device:</strong> #{hostname} | <strong>Serial:</strong> #{serial}
    </div>
    """
  end

  defp render_device_info(_), do: ""

  defp render_measurements(measurements) when map_size(measurements) == 0 do
    """
    <div class="no-data">
      Waiting for sensor data...
    </div>
    """
  end

  defp render_measurements(measurements) do
    cards =
      measurements
      |> Enum.reject(fn {key, _} -> key in [:hostname, :serial_number] end)
      |> Enum.map(fn {key, value} -> render_card(key, value) end)
      |> Enum.join("\n")

    """
    <div class="grid">
      #{cards}
    </div>
    """
  end

  defp render_card(key, value) when is_number(value) do
    {label, unit, icon} = format_sensor_label(key)
    formatted_value = :erlang.float_to_binary(value / 1, decimals: 1)

    """
    <div class="card">
      <div class="label">#{icon} #{label}</div>
      <div class="value">
        #{formatted_value}<span class="unit">#{unit}</span>
      </div>
    </div>
    """
  end

  defp render_card(key, value) do
    {label, _, icon} = format_sensor_label(key)

    """
    <div class="card">
      <div class="label">#{icon} #{label}</div>
      <div class="value" style="font-size: 2rem;">
        #{inspect(value)}
      </div>
    </div>
    """
  end

  defp format_sensor_label(:temperature_c), do: {"Temperature", "°C", "🌡️"}
  defp format_sensor_label(:humidity_rh), do: {"Humidity", "%", "💧"}
  defp format_sensor_label(:pressure_pa), do: {"Pressure", "Pa", "🔽"}
  defp format_sensor_label(:altitude_m), do: {"Altitude", "m", "⛰️"}
  defp format_sensor_label(:light_lumens), do: {"Light", "lux", "💡"}
  defp format_sensor_label(:voc_index), do: {"VOC Index", "", "🌫️"}
  defp format_sensor_label(:co2_eq_ppm), do: {"CO₂", "ppm", "💨"}
  defp format_sensor_label(:tvoc_ppb), do: {"TVOC", "ppb", "🌫️"}
  defp format_sensor_label(key), do: {key |> to_string() |> String.replace("_", " ") |> String.capitalize(), "", "📊"}

  # System page rendering functions
  defp render_system_sections(info) do
    """
    <div class="section">
      <div class="section-title">🖥️ Device Information</div>
      <div class="info-row">
        <div class="info-label">Hostname</div>
        <div class="info-value">#{info.hostname}</div>
      </div>
      <div class="info-row">
        <div class="info-label">Serial Number</div>
        <div class="info-value">#{info.serial_number}</div>
      </div>
      <div class="info-row">
        <div class="info-label">Uptime</div>
        <div class="info-value">#{info.uptime}</div>
      </div>
      <div class="info-row">
        <div class="info-label">Firmware Version</div>
        <div class="info-value">#{info.firmware_version}</div>
      </div>
    </div>

    <div class="section">
      <div class="section-title">📡 Network Information</div>
      #{render_ip_addresses(info.ip_addresses)}
      #{render_wifi_info(info.wifi_info)}
    </div>

    <div class="section">
      <div class="section-title">💻 System Resources</div>
      <div class="info-row">
        <div class="info-label">Erlang/OTP Version</div>
        <div class="info-value">#{info.erlang_version}</div>
      </div>
      <div class="info-row">
        <div class="info-label">Elixir Version</div>
        <div class="info-value">#{info.elixir_version}</div>
      </div>
      <div class="info-row">
        <div class="info-label">Total Memory</div>
        <div class="info-value">#{info.memory.total}</div>
      </div>
      <div class="info-row">
        <div class="info-label">Process Memory</div>
        <div class="info-value">#{info.memory.processes}</div>
      </div>
      <div class="info-row">
        <div class="info-label">System Memory</div>
        <div class="info-value">#{info.memory.system}</div>
      </div>
      <div class="info-row">
        <div class="info-label">Load Average</div>
        <div class="info-value">#{format_load(info.load_average)}</div>
      </div>
    </div>
    """
  end

  defp render_ip_addresses(ip_map) when map_size(ip_map) == 0 do
    """
    <div class="info-row">
      <div class="info-label">IP Addresses</div>
      <div class="info-value">No network interfaces found</div>
    </div>
    """
  end

  defp render_ip_addresses(ip_map) do
    ip_map
    |> Enum.map(fn {interface, addrs} ->
      addrs_str = Enum.join(addrs, ", ")
      """
      <div class="info-row">
        <div class="info-label">#{interface}</div>
        <div class="info-value">#{addrs_str}</div>
      </div>
      """
    end)
    |> Enum.join("\n")
  end

  defp render_wifi_info(%{connected: true, ssid: ssid, signal_percent: signal}) when not is_nil(signal) do
    """
    <div class="info-row">
      <div class="info-label">WiFi Status</div>
      <div class="info-value status-connected">✓ Connected</div>
    </div>
    <div class="info-row">
      <div class="info-label">SSID</div>
      <div class="info-value">#{ssid}</div>
    </div>
    <div class="info-row">
      <div class="info-label">Signal Strength</div>
      <div class="info-value">#{signal}%</div>
    </div>
    """
  end

  defp render_wifi_info(%{connected: true, ssid: ssid}) do
    """
    <div class="info-row">
      <div class="info-label">WiFi Status</div>
      <div class="info-value status-connected">✓ Connected</div>
    </div>
    <div class="info-row">
      <div class="info-label">SSID</div>
      <div class="info-value">#{ssid}</div>
    </div>
    """
  end

  defp render_wifi_info(%{connected: false}) do
    """
    <div class="info-row">
      <div class="info-label">WiFi Status</div>
      <div class="info-value status-disconnected">✗ Disconnected</div>
    </div>
    """
  end

  defp format_load(load) when is_float(load) do
    Float.round(load, 2) |> to_string()
  end

  defp format_load(load), do: to_string(load)
end
