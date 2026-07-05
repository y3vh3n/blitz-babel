#!/usr/bin/env elixir
# core_api.exs — оркестратор blitz-babel.
#
# Сознательно без Mix/Hex-зависимостей (в песочнице нет доступа к hex.pm,
# да и для CLI-оркестратора одного файла они не нужны) — только чистый
# OTP: Port для вызова внешних бинарников/скриптов, :dets для хранения
# снапшотов сессий на диске.
#
# Использование:
#   elixir core_api.exs card <wn8> <winrate> <dmg> <battles> [--lang=LANG] [--out=file.png]
#   elixir core_api.exs session-save <nickname> <wn8> <winrate> <dmg> <battles>
#   elixir core_api.exs session-diff <nickname> <wn8> <winrate> <dmg> <battles>

defmodule BlitzBabel.CoreApi do
  @renderers_dir Path.expand("../../renderers", __DIR__)
  @ppm2png Path.expand("../../scripts/ppm2png.sh", __DIR__)
  @dets_file ~c"sessions.dets"

  @renderer_cmd %{
    "c" => {"c/render", []},
    "cpp" => {"cpp/render", []},
    "python" => {"python3", ["python/render.py"]},
    "haskell" => {"runghc", ["haskell/render.hs"]},
    "ocaml" => {"ocaml", ["ocaml/render.ml"]},
    "lisp" => {"sbcl", ["--script", "lisp/render.lisp"]},
    "scheme" => {"guile", ["scheme/render.scm"]},
    "erlang" => {"escript", ["erlang/render.erl"]},
    "lua" => {"lua5.4", ["lua/render.lua"]},
    "ruby" => {"ruby", ["ruby/render.rb"]},
    "php" => {"php", ["php/render.php"]},
    "perl" => {"perl", ["perl/render.pl"]},
    "tcl" => {"tclsh8.6", ["tcl/render.tcl"]},
    "bash" => {"bash", ["bash/render.sh"]},
    "awk" => {"awk", ["-f", "awk/render.awk"]},
    "r" => {"Rscript", ["r/render.R"]},
    "d" => {"d/render", []},
    "ada" => {"ada/render", []},
    "pascal" => {"pascal/render", []},
    "cobol" => {"cobol/render", []},
    "forth" => {"gforth", ["forth/render.fs"]},
    "asm" => {"asm/render", []}
  }

  def main(["card", wn8, wr, dmg, battles | rest]) do
    opts = parse_opts(rest)
    lang = Map.get(opts, "lang") || random_lang()
    out = Map.get(opts, "out") || "card_#{lang}.png"

    case render(lang, wn8, wr, dmg, battles) do
      {:ok, ppm_path} ->
        {_, 0} = System.cmd(@ppm2png, [ppm_path, out])
        IO.puts("rendered by #{lang} -> #{out}")

      {:error, reason} ->
        IO.puts(:stderr, "render failed (#{lang}): #{reason}")
        System.halt(1)
    end
  end

  def main(["session-save", nick, wn8, wr, dmg, battles]) do
    snap = %{wn8: to_i(wn8), wr: to_i(wr), dmg: to_i(dmg), battles: to_i(battles), ts: System.os_time(:second)}
    with_dets(fn table ->
      :dets.insert(table, {nick, snap})
    end)
    IO.puts("saved snapshot for #{nick}")
  end

  def main(["session-diff", nick, wn8, wr, dmg, battles]) do
    now = %{wn8: to_i(wn8), wr: to_i(wr), dmg: to_i(dmg), battles: to_i(battles)}

    with_dets(fn table ->
      case :dets.lookup(table, nick) do
        [{^nick, prev}] ->
          IO.puts("сессия #{nick}:")
          IO.puts("  WN8:     #{signed(now.wn8 - prev.wn8)}")
          IO.puts("  winrate: #{signed(now.wr - prev.wr)}")
          IO.puts("  dmg:     #{signed(now.dmg - prev.dmg)}")
          IO.puts("  battles: +#{now.battles - prev.battles}")

        [] ->
          IO.puts("нет сохранённого снапшота для #{nick} — сначала session-save")
      end
    end)
  end

  def main(_) do
    IO.puts(:stderr, "usage: core_api.exs card|session-save|session-diff ...")
    System.halt(1)
  end

  defp render(lang, wn8, wr, dmg, battles) do
    case Map.fetch(@renderer_cmd, lang) do
      :error ->
        {:error, "unknown renderer #{lang}"}

      {:ok, {cmd, prefix_args}} ->
        bin = if String.contains?(cmd, "/"), do: Path.join(@renderers_dir, cmd), else: cmd
        args = Enum.map(prefix_args, &Path.join(@renderers_dir, &1)) ++ [wn8, wr, dmg, battles]

        case System.cmd(bin, args, cd: @renderers_dir) do
          {ppm, 0} ->
            tmp = Path.join(System.tmp_dir!(), "card_#{lang}_#{:erlang.unique_integer([:positive])}.ppm")
            File.write!(tmp, ppm)
            {:ok, tmp}

          {err, code} ->
            {:error, "exit #{code}: #{String.slice(err, 0, 200)}"}
        end
    end
  end

  defp random_lang, do: @renderer_cmd |> Map.keys() |> Enum.random()

  defp with_dets(fun) do
    {:ok, table} = :dets.open_file(:sessions, file: @dets_file)
    try do
      fun.(table)
    after
      :dets.close(table)
    end
  end

  defp to_i(s), do: s |> Integer.parse() |> elem(0)
  defp signed(n) when n >= 0, do: "+#{n}"
  defp signed(n), do: "#{n}"

  defp parse_opts(args) do
    args
    |> Enum.filter(&String.starts_with?(&1, "--"))
    |> Enum.map(fn a ->
      [k, v] = a |> String.trim_leading("--") |> String.split("=", parts: 2)
      {k, v}
    end)
    |> Map.new()
  end
end

BlitzBabel.CoreApi.main(System.argv())
