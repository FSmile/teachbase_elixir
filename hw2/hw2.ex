defmodule Hw2.Tram do
  @moduledoc """
  Конечный автомат Трамвая на основе GenServer.

  Состояния:
    :off        —  выключен
    :on          — включен, двери закрыты
    :moving      — движется между остановками
    :stop        — на остановке, двери закрыты
    :doors_open  — на остановке, двери открыты
    :emergency   — аварийная ситуация

  Диаграмма переходов:

      :off -- power_on --> :on
      :on -- depart --> :moving
      :on -- power_off --> :off
      :moving -- arrive --> :stop
      :stop -- open_doors --> :doors_open
      :doors_open --close_doors--> :stop
      :stop -- depart --> :moving
      * -- emergency --> :emergency
      :emergency -- reset --> :off
  """

  use GenServer

  #--API---------------------------------------------------

  def start_link(opts \\ []) do
    name = Keyword.get(opts, :name)
    GenServer.start_link(__MODULE__, opts, name: name)
  end

  def power_on(tram), do: GenServer.call(tram, :power_on)
  def power_off(tram), do: GenServer.call(tram, :power_off)
  def depart(tram), do: GenServer.call(tram, :depart)
  def arrive(tram), do: GenServer.call(tram, :arrive)
  def open_doors(tram), do: GenServer.call(tram, :open_doors)
  def close_doors(tram), do: GenServer.call(tram, :close_doors)
  def emergency(tram), do: GenServer.cast(tram, :emergency)
  def reset(tram), do: GenServer.call(tram, :reset)

  def state(tram), do: GenServer.call(tram, :state)

  #--Callbacks---------------------------------------------

  @impl true
  def init(_opts) do
    {:ok, :off}
  end

  @impl true
  def handle_call(:power_on, _from, :off), do: {:reply, :ok, :on}
  def handle_call(:power_off, _from, :on), do: {:reply, :ok, :off}
  def handle_call(:depart, _from, state) when state in [:on, :stop], do: {:reply, :ok, :moving}
  def handle_call(:arrive, _from, :moving), do: {:reply, :ok, :stop}
  def handle_call(:open_doors, _from, :stop), do: {:reply, :ok, :doors_open}
  def handle_call(:close_doors, _from, :doors_open), do: {:reply, :ok, :stop}
  def handle_call(:reset, _from, :emergency), do: {:reply, :ok, :off}
  def handle_call(:state, _from, state), do: {:reply, state, state}

  def handle_call(action, _from, state) do
    {:reply, {:error, {:invalid, state, action}}, state}
  end

  @impl true
  def handle_cast(:emergency, _state), do: {:noreply, :emergency}
end
