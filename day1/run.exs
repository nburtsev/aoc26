defmodule Day1 do
  def solution(path) do
    {:ok, contents} = File.read(path)

    contents
    |> String.split("\n", trim: true)
    |> Enum.map(&String.to_integer/1)
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_key, count} -> count end)
    |> Enum.slice(0..2)
    |> Enum.product_by(fn {key, _count} -> key end)
    |> IO.inspect(charlists: :as_lists)
  end
end

Day1.solution("input_test.txt")
Day1.solution("input.txt")
