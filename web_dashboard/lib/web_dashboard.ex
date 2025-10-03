defmodule WebDashboard do
  use GenServer
  require Logger

  def start_link(options \\ %{}) do
    GenServer.start_link(__MODULE__, options, name: __MODULE__)
  end

  @impl true
  def init(options) do
    port = options[:port] || 8080

    state = %{
      measurements: %{},
      port: port
    }

    # Start the web server
    case Plug.Cowboy.http(WebDashboard.Router, [], port: port, ref: make_ref(port)) do
      {:ok, _} ->
        Logger.info("WebDashboard HTTP server started on port #{port}")
        {:ok, state}

      {:error, :eaddrinuse} ->
        Logger.warning("Port #{port} already in use, WebDashboard running without web server")
        {:ok, state}

      {:error, reason} ->
        Logger.error("Failed to start WebDashboard HTTP server: #{inspect(reason)}")
        {:ok, state}
    end
  end

  defp make_ref(port), do: :"web_dashboard_#{port}"

  @doc """
  Update measurements - called by Publisher
  """
  def update_measurements(measurements) do
    GenServer.cast(__MODULE__, {:update_measurements, measurements})
  end

  @doc """
  Get current measurements - called by web endpoint
  """
  def get_measurements do
    GenServer.call(__MODULE__, :get_measurements)
  end

  @impl true
  def handle_cast({:update_measurements, measurements}, state) do
    Logger.debug("WebDashboard received measurements: #{inspect(measurements)}")
    {:noreply, %{state | measurements: measurements}}
  end

  @impl true
  def handle_call(:get_measurements, _from, state) do
    {:reply, state.measurements, state}
  end
end
