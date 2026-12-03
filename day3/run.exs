defmodule Aoc do
  defp check_square(tree_map, {x1, y1}, {x2, y2}) do
    delta = x2 - x1

    if Map.has_key?(tree_map, {x1, y1 + delta}) && Map.has_key?(tree_map, {x2, y2 + delta}),
      do: 1,
      else: 0
  end

  defp check_square2(tree_map, {x1, y1}, {x2, y2}) do
    dx = x2 - x1
    dy = y2 - y1

    if Map.has_key?(tree_map, {x1 - dy, y1 + dx}) && Map.has_key?(tree_map, {x2 - dy, y2 + dx}),
      do: 1,
      else: 0
  end

  def part1(path) do
    {:ok, contents} = File.read(path)

    input =
      contents
      |> String.split("\n", trim: true)
      |> Enum.map(&String.graphemes/1)

    tree_map =
      for {row, y} <- Enum.with_index(input),
          {cell, x} <- Enum.with_index(row),
          cell != ".",
          into: %{},
          do: {{x, y}, cell}

    tree_map
    |> Map.keys()
    |> Enum.reduce(0, fn {x, y}, acc ->
      candidates =
        tree_map
        |> Enum.filter(fn {{x2, y2}, _} -> y2 == y && x2 > x end)

      squares =
        candidates
        |> Enum.reduce(0, fn {{x2, y2}, _}, acc2 ->
          acc2 + check_square(tree_map, {x, y}, {x2, y2})
        end)

      acc + squares
    end)
    |> IO.inspect()
  end

  def part2(path) do
    {:ok, contents} = File.read(path)

    input =
      contents
      |> String.split("\n", trim: true)
      |> Enum.map(&String.graphemes/1)

    tree_map =
      for {row, y} <- Enum.with_index(input),
          {cell, x} <- Enum.with_index(row),
          cell != ".",
          into: %{},
          do: {{x, y}, cell}

    tree_map
    |> Map.keys()
    |> Enum.reduce(0, fn {x, y}, acc ->
      candidates =
        tree_map
        |> Enum.filter(fn {{x2, y2}, _} -> y2 >= y && x2 > x end)

      squares =
        candidates
        |> Enum.reduce(0, fn {{x2, y2}, _}, acc2 ->
          acc2 + check_square2(tree_map, {x, y}, {x2, y2})
        end)

      acc + squares
    end)
    |> IO.inspect()
  end
end

Aoc.part1(Path.join(__DIR__, "input_test.txt"))
Aoc.part1(Path.join(__DIR__, "input.txt"))
Aoc.part2(Path.join(__DIR__, "input_test.txt"))
Aoc.part2(Path.join(__DIR__, "input.txt"))
