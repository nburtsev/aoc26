defmodule Day2 do
  @waypoints %{
    "r" => 1,
    "o" => 2,
    "y" => 3,
    "g" => 4,
    "b" => 5,
    "v" => 6
  }

  def calculate(program) do
    program
    |> String.graphemes()
    |> Enum.reduce({"r", 0}, fn x, {position, acc} ->
      {x, acc + distance(position, x)}
    end)
  end

  def solution(path) do
    {:ok, contents} = File.read(path)

    contents
    |> String.trim()
    |> calculate()
    |> IO.inspect(charlists: :as_lists)
  end

  def distance(a, b) do
    aa = Map.get(@waypoints, a)
    bb = Map.get(@waypoints, b)
    if bb <= aa, do: 6 - aa + bb, else: bb - aa
  end

  defp add(counts, _p, acc) when map_size(counts) == 0 do
    acc
  end

  defp add(counts, p, acc) do
    next = counts |> Map.keys() |> Enum.max_by(&distance(p, &1))
    {n, counts} = Map.pop(counts, next)
    add(counts, next, acc <> String.duplicate(next, n))
  end

  def solution2(path) do
    {:ok, contents} = File.read(path)

    counts = contents |> String.trim() |> String.graphemes() |> Enum.frequencies()

    add(counts, "r", "")
    |> calculate()
    |> IO.inspect()
  end
end

Day2.solution("input_test.txt")
Day2.solution("input.txt")

Day2.solution2("input_test.txt")
Day2.solution2("input.txt")
