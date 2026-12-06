defmodule Aoc do
  defp build_barcode(instruction, length) do
    i = String.length(instruction)
    String.duplicate(instruction, div(length, i) + 1) |> String.slice(0, length)
  end

  defp count_known(barcode) do
    barcode |> String.graphemes() |> Enum.count(fn s -> s != "?" end)
  end

  defp did_we_guess_right(unknown_barcode, constructed_barcode) do
    matches =
      Enum.zip(String.graphemes(unknown_barcode), String.graphemes(constructed_barcode))
      |> Enum.count(fn {a, b} -> a == "?" || a == b end)

    matches == String.length(unknown_barcode)
  end

  @colors ["r", "o", "y", "g", "b", "v"]

  defp build_templates(s), do: s |> String.graphemes() |> expand()
  defp expand([]), do: [""]

  defp expand(["?" | rest]) do
    tails = expand(rest)
    for c <- @colors, t <- tails, do: c <> t
  end

  defp expand([ch | rest]) do
    for t <- expand(rest), do: ch <> t
  end

  def part1(path) do
    {:ok, contents} = File.read(path)

    contents
    |> String.split("\n", trim: true)
    |> Enum.reduce(0, fn unknown_barcode, acc ->
      c =
        Enum.find(
          1..String.length(unknown_barcode),
          fn len ->
            unknown_barcode
            |> String.slice(0, len)
            |> build_templates()
            |> Enum.map(fn template ->
              build_barcode(template, String.length(unknown_barcode))
            end)
            |> Enum.any?(&did_we_guess_right(unknown_barcode, &1))
          end
        )

      acc + c
    end)
    |> IO.inspect()
  end

  def part2(path) do
    {:ok, contents} = File.read(path)

    input =
      contents
      |> String.split("\n", trim: true)
      |> IO.inspect()
  end
end

Aoc.part1(Path.join(__DIR__, "input_test.txt"))
Aoc.part1(Path.join(__DIR__, "input.txt"))
Aoc.part1(Path.join(__DIR__, "input_test2.txt"))
# Aoc.part1(Path.join(__DIR__, "input2.txt"))
