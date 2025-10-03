defmodule WebDashboard.SystemInfo do
  @moduledoc """
  Gathers system information for display on the /system page
  """

  def get_system_info do
    %{
      hostname: get_hostname(),
      serial_number: get_serial_number(),
      ip_addresses: get_ip_addresses(),
      wifi_info: get_wifi_info(),
      uptime: get_uptime(),
      memory: get_memory_info(),
      load_average: get_load_average(),
      erlang_version: get_erlang_version(),
      elixir_version: get_elixir_version(),
      firmware_version: get_firmware_version()
    }
  end

  defp get_hostname do
    case :inet.gethostname() do
      {:ok, hostname} -> to_string(hostname)
      _ -> "Unknown"
    end
  end

  defp get_serial_number do
    if Code.ensure_loaded?(Nerves.Runtime) do
      Nerves.Runtime.serial_number()
    else
      "N/A (not on Nerves device)"
    end
  end

  defp get_ip_addresses do
    case :inet.getifaddrs() do
      {:ok, if_addrs} ->
        if_addrs
        |> Enum.filter(fn {name, _} -> name not in [~c"lo", ~c"lo0"] end)
        |> Enum.map(fn {name, opts} ->
          addrs =
            opts
            |> Enum.filter(fn {key, _} -> key == :addr end)
            |> Enum.map(fn {:addr, addr} -> format_ip(addr) end)
            |> Enum.reject(&(&1 == nil))

          {to_string(name), addrs}
        end)
        |> Enum.reject(fn {_, addrs} -> addrs == [] end)
        |> Map.new()

      _ ->
        %{}
    end
  end

  defp format_ip({a, b, c, d}) when is_integer(a) do
    "#{a}.#{b}.#{c}.#{d}"
  end

  defp format_ip({a, b, c, d, e, f, g, h}) when is_integer(a) do
    parts = [a, b, c, d, e, f, g, h]
    parts
    |> Enum.map(&Integer.to_string(&1, 16))
    |> Enum.join(":")
  end

  defp format_ip(_), do: nil

  defp get_wifi_info do
    if Code.ensure_loaded?(VintageNet) do
      case VintageNet.get(["interface", "wlan0", "connection"]) do
        :internet ->
          ssid = VintageNet.get(["interface", "wlan0", "wifi", "ssid"]) || "Unknown"
          frequency = VintageNet.get(["interface", "wlan0", "wifi", "frequency"])
          signal = VintageNet.get(["interface", "wlan0", "wifi", "signal_percent"])

          %{
            connected: true,
            ssid: ssid,
            frequency: frequency,
            signal_percent: signal
          }

        :lan ->
          %{connected: true, ssid: "Connected (LAN)", frequency: nil, signal_percent: nil}

        _ ->
          %{connected: false, ssid: nil, frequency: nil, signal_percent: nil}
      end
    else
      %{connected: false, ssid: "N/A", frequency: nil, signal_percent: nil}
    end
  end

  defp get_uptime do
    {uptime_ms, _} = :erlang.statistics(:wall_clock)
    seconds = div(uptime_ms, 1000)

    days = div(seconds, 86400)
    hours = div(rem(seconds, 86400), 3600)
    minutes = div(rem(seconds, 3600), 60)
    secs = rem(seconds, 60)

    cond do
      days > 0 -> "#{days}d #{hours}h #{minutes}m"
      hours > 0 -> "#{hours}h #{minutes}m #{secs}s"
      minutes > 0 -> "#{minutes}m #{secs}s"
      true -> "#{secs}s"
    end
  end

  defp get_memory_info do
    mem = :erlang.memory()
    total = Keyword.get(mem, :total, 0)
    processes = Keyword.get(mem, :processes, 0)
    system = Keyword.get(mem, :system, 0)

    %{
      total: format_bytes(total),
      processes: format_bytes(processes),
      system: format_bytes(system)
    }
  end

  defp format_bytes(bytes) when bytes >= 1_073_741_824 do
    "#{Float.round(bytes / 1_073_741_824, 2)} GB"
  end

  defp format_bytes(bytes) when bytes >= 1_048_576 do
    "#{Float.round(bytes / 1_048_576, 2)} MB"
  end

  defp format_bytes(bytes) when bytes >= 1024 do
    "#{Float.round(bytes / 1024, 2)} KB"
  end

  defp format_bytes(bytes), do: "#{bytes} B"

  defp get_load_average do
    case :cpu_sup.avg1() do
      load when is_integer(load) -> load / 256
      _ -> "N/A"
    end
  rescue
    _ -> "N/A"
  end

  defp get_erlang_version do
    :erlang.system_info(:otp_release) |> to_string()
  end

  defp get_elixir_version do
    System.version()
  end

  defp get_firmware_version do
    if Code.ensure_loaded?(Nerves.Runtime) do
      Nerves.Runtime.KV.get_active("nerves_fw_version") || "Unknown"
    else
      "N/A (not on Nerves device)"
    end
  end
end
