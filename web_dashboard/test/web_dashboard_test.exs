defmodule WebDashboardTest do
  use ExUnit.Case, async: false
  doctest WebDashboard

  setup do
    # Stop WebDashboard if it's already running
    case Process.whereis(WebDashboard) do
      nil -> :ok
      pid -> GenServer.stop(pid)
    end

    # Wait a moment for cleanup
    Process.sleep(10)

    # Start WebDashboard for testing
    {:ok, pid} = WebDashboard.start_link(%{port: 8081})

    on_exit(fn ->
      if Process.alive?(pid) do
        GenServer.stop(pid)
      end
    end)

    :ok
  end

  test "updates and retrieves measurements" do
    measurements = %{
      temperature_c: 23.5,
      humidity_rh: 65.0,
      pressure_pa: 101325,
      hostname: "test-device",
      serial_number: "TEST123"
    }

    WebDashboard.update_measurements(measurements)

    # Give it a moment to process the cast
    Process.sleep(10)

    retrieved = WebDashboard.get_measurements()
    assert retrieved == measurements
  end

  test "initializes with empty measurements" do
    measurements = WebDashboard.get_measurements()
    assert measurements == %{}
  end

  test "updates measurements multiple times" do
    first_measurements = %{temperature_c: 20.0}
    second_measurements = %{temperature_c: 25.0, humidity_rh: 50.0}

    WebDashboard.update_measurements(first_measurements)
    Process.sleep(10)
    assert WebDashboard.get_measurements() == first_measurements

    WebDashboard.update_measurements(second_measurements)
    Process.sleep(10)
    assert WebDashboard.get_measurements() == second_measurements
  end
end
