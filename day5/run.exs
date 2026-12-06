defmodule Aoc do
  defp parse_operation(x) do
    case Integer.parse(x) do
      {int, ""} -> int
      _ -> String.graphemes(x)
    end
  end

  # [N]
  defp do_operation(acc, x) when is_integer(x), do: acc * 10 + x
  # [*N]
  defp do_operation(acc, ["*", x]), do: acc * String.to_integer(x)
  # [/N]
  defp do_operation(acc, ["/", x]), do: div(acc, String.to_integer(x))
  # [N->N]
  defp do_operation(acc, [a, "-", ">", b]) do
    {aa, bb} = {String.to_integer(a), String.to_integer(b)}

    acc
    |> Integer.digits()
    |> Enum.map(fn
      ^aa -> bb
      d -> d
    end)
    |> Integer.undigits()
  end

  # [oct]
  defp do_operation(acc, ["o", "c", "t"]) do
    acc
    |> Integer.to_string(8)
    |> String.to_integer()
  end

  # [bksp]
  defp do_operation(acc, ["b", "k", "s", "p"]) when acc < 10, do: 0
  defp do_operation(acc, ["b", "k", "s", "p"]), do: div(acc, 10)

  defp parse_input(path) do
    path
    |> File.read!()
    |> String.trim()
    |> String.replace(~r/[\[\]]/, "")
    |> String.split(" ", trim: true)
    |> Enum.map(&parse_operation/1)
  end

  defp explore(_ops, [], seen, _depth, _max), do: seen
  defp explore(_ops, _previous_results, seen, 0, _max), do: seen

  defp explore(ops, previous_results, seen, depth, max) do
    next =
      previous_results
      |> Enum.flat_map(fn acc -> Enum.map(ops, &do_operation(acc, &1)) end)
      |> Enum.filter(&(&1 <= max))
      |> Enum.uniq()
      |> Enum.reject(&MapSet.member?(seen, &1))

    explore(ops, next, MapSet.union(seen, MapSet.new(next)), next_depth(depth), max)
  end

  defp next_depth(:infinity), do: :infinity
  defp next_depth(n), do: n - 1

  def part1(path) do
    path
    |> parse_input()
    |> explore([0], MapSet.new([0]), 3, :infinity)
    |> Enum.sum()
    |> IO.inspect()
  end

  def part2(path) do
    path
    |> parse_input()
    |> explore([0], MapSet.new([0]), :infinity, 9999)
    |> Enum.sum()
    |> IO.inspect()
  end
end

Aoc.part1(Path.join(__DIR__, "input_test.txt"))
Aoc.part1(Path.join(__DIR__, "input.txt"))
Aoc.part2(Path.join(__DIR__, "input_test.txt"))
Aoc.part2(Path.join(__DIR__, "input.txt"))
