defmodule Hw1 do
  @moduledoc """
  Модуль который работает как эхо сервер;
  получает сообщение :ping и высылает обратно
  туплу {:pong, node()}
  """

  @doc """
  iex.bat --name app_a@127.0.0.1 -S mix
  ## Examples

      iex> pid = Hw1.start()
      iex> send(pid, {:ping, self()})
      iex> flush()
      {:pong, :"app_a@127.0.0.1"}
      :ok

  """
  def start do
    spawn(fn -> loop() end)
  end

  def loop do
    receive do
      {:ping, pid_dest} ->
        send(pid_dest, {:pong, node()})
        loop()

      :stop ->
        :ok
    end
  end

end
