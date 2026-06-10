defmodule AppB.MixProject do
  use Mix.Project

  def project do
    [
      app: :app_b,
      version: "0.1.0",
      build_path: "../app_a/_build",
      deps_path: "../app_a/deps",
      lockfile: "../app_a/mix.lock",
      deps: [{:user_dep, path: "../user_dep"}]
    ]
  end
end
