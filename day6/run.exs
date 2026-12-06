defmodule Aoc do
  defp parse_input(path) do
    path
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.reduce(%{}, fn x, acc ->
      [id, connections] = String.split(x, "-")

      connections
      |> String.split(",")
      |> Enum.reduce(acc, fn c, acc ->
        acc
        |> Map.update(id, MapSet.new([c]), &MapSet.put(&1, c))
        |> Map.update(c, MapSet.new([id]), &MapSet.put(&1, id))
      end)
    end)
    |> Map.new(fn {k, v} -> {k, MapSet.to_list(v)} end)
  end

  defp explore(_graph, [], dist, _d, _limit), do: dist
  defp explore(_graph, _previous, dist, d, limit) when d >= limit, do: dist

  defp explore(graph, previous, dist, d, limit) do
    {next, dist} =
      Enum.reduce(previous, {[], dist}, fn node, acc ->
        graph
        |> Map.fetch!(node)
        |> Enum.reduce(acc, fn n, {next, dist} ->
          if Map.has_key?(dist, n),
            do: {next, dist},
            else: {[n | next], Map.put(dist, n, d + 1)}
        end)
      end)

    explore(graph, next, dist, d + 1, limit)
  end

  def part1(path) do
    graph = parse_input(path)

    side = graph |> map_size() |> :math.sqrt() |> round()
    len = div(side, 2)

    graph
    |> Map.keys()
    |> Enum.filter(fn id ->
      graph
      |> distances(id, len)
      |> Enum.filter(fn {n, _} -> length(graph[n]) == 3 end)
      |> Enum.map(&elem(&1, 1))
      |> then(&(length(&1) == 4 and Enum.all?(&1, fn d -> d == len end)))
    end)
    |> IO.inspect()
  end

  defp distances(graph, start, limit), do: explore(graph, [start], %{start => 0}, 0, limit)

  def part2(path, coords, target) do
    graph = parse_input(path)

    side = graph |> map_size() |> :math.sqrt() |> round()
    n = side - 1
    len = map_size(graph)

    [a | rest] = for {id, conns} <- graph, length(conns) == 2, do: id
    da = distances(graph, a, len)
    b = Enum.find(rest, &(da[&1] == n))
    db = distances(graph, b, len)

    local_coords = fn v -> {div(da[v] - db[v] + n, 2), div(da[v] + db[v] - n, 2)} end

    known = Enum.zip(["1", "2", "3"], coords)

    orientations = [
      fn x, y -> {x, y} end,
      fn x, y -> {-x, y} end,
      fn x, y -> {x, -y} end,
      fn x, y -> {-x, -y} end,
      fn x, y -> {y, x} end,
      fn x, y -> {-y, x} end,
      fn x, y -> {y, -x} end,
      fn x, y -> {-y, -x} end
    ]

    shifts = fn orientation ->
      Enum.map(known, fn {id, {gx, gy}} ->
        {lx, ly} = local_coords.(id)
        {ox, oy} = orientation.(lx, ly)
        {gx - ox, gy - oy}
      end)
    end

    orientation =
      Enum.find(orientations, fn o -> shifts.(o) |> Enum.uniq() |> length() == 1 end)

    [{dx, dy} | _] = shifts.(orientation)

    {lx, ly} = local_coords.(target)
    {ox, oy} = orientation.(lx, ly)
    IO.inspect({ox + dx, oy + dy})
  end
end

Aoc.part1(Path.join(__DIR__, "input_test.txt"))
Aoc.part1(Path.join(__DIR__, "input.txt"))

Aoc.part2(Path.join(__DIR__, "input_test.txt"), [{11, 20}, {10, 22}, {12, 20}], "7")
Aoc.part2(Path.join(__DIR__, "input.txt"), [{47, 30}, {29, 59}, {56, 35}], "2026")
