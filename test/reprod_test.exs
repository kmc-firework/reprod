defmodule ReprodTest do
  use ExUnit.Case
  doctest Reprod

  test "greets the world" do
    assert Reprod.hello() == :world
  end
end
