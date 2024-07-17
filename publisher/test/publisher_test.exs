defmodule publisherTest do
  use ExUnit.Case
  doctest publisher

  test "greets the world" do
    assert publisher.hello() == :world
  end
end
