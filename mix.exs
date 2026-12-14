defmodule Reviews.MixProject do
  use Mix.Project

  def project do
    [
      app: :reviews,
      version: "0.0.5",
      elixir: "~> 1.20",
      description: "Code-review tool for arbitrary diffs (Phoenix + Rust CLI).",
      package: [
        licenses: ["MIT"],
        links: %{"GitHub" => "https://github.com/figitaki/reviews"}
      ],
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      releases: releases(),
      compilers: [:phoenix_live_view] ++ Mix.compilers(),
      listeners: [Phoenix.CodeReloader]
    ]
  end

  defp releases do
    [
      reviews: [
        include_executables_for: [:unix],
        applications: [runtime_tools: :permanent]
      ]
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {Reviews.Application, []},
      extra_applications: [:logger, :runtime_tools, :inets, :ssl]
    ]
  end

  def cli do
    [
      preferred_envs: [precommit: :test]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:phoenix, "~> 1.8.19"},
      {:phoenix_ecto, "~> 4.5"},
      {:ecto_sql, "~> 3.13"},
      {:postgrex, ">= 0.0.0"},
      {:phoenix_html, "~> 4.4"},
      {:phoenix_live_reload, "~> 1.2", only: :dev},
      {:phoenix_live_view, "~> 1.2.17"},
      {:lazy_html, ">= 0.1.13", only: :test},
      {:sobelow, "== 0.18.1", only: [:dev, :test], runtime: false},
      {:phoenix_live_dashboard, "~> 0.9.1"},
      {:esbuild, "~> 0.10", runtime: Mix.env() == :dev},
      {:tailwind, "~> 0.5", runtime: Mix.env() == :dev},
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 1.0"},
      {:dns_cluster, "~> 0.3.0"},
      {:bandit, "~> 1.14.1"},
      {:ueberauth, "~> 0.10"},
      {:ueberauth_github, "~> 0.8"},
      {:req, "~> 0.5"},
      {:joken, "~> 2.6"},
      # Pinned to releases at least 7 days old (AGENTS.md); 0.15.2 and
      # mdex_native 0.3.8 qualify from 2026-12-20.
      {:mdex, "== 0.15.1"},
      {:mdex_native, "== 0.3.6"},
      {:fastest_mcp, "~> 1.0.1"},
      # Reads the deployment config file (Reviews.ConfigFile). yamerl comes
      # with it, and through fastest_mcp already. Pinned to 2.13.0 (at least
      # 7 days old, fixes EEF-CVE-2026-140436); 2.13.1 qualifies from 2026-12-20.
      {:yaml_elixir, "== 2.13.0"},
      # idna 7.1.0 has EEF-CVE-2026-117678. jsv (through fastest_mcp) still
      # asks for ~> 6.0 or ~> 7.0; drop the override once it allows 8.
      {:idna, "~> 8.0", override: true},
      # The OAuth issuer (Reviews.OAuth). Not on Hex yet; pinned to the merge
      # of figitaki/gatekeep#7 (client assertion jtis of up to 256 bytes).
      {:gatekeep, github: "figitaki/gatekeep", ref: "d1c5cc3e99d739ab74f15b19c7dbf55ed99f3228"}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "ecto.setup", "assets.setup", "assets.build"],
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"],
      "assets.setup": ["tailwind.install --if-missing", "esbuild.install --if-missing"],
      "assets.build": ["compile", "tailwind reviews", "esbuild reviews"],
      "assets.deploy": [
        "tailwind reviews --minify",
        "esbuild reviews --minify",
        "phx.digest"
      ],
      precommit: ["compile --warnings-as-errors", "deps.unlock --unused", "format", "test"]
    ]
  end
end
