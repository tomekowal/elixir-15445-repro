defmodule AppA.MixProject do
  use Mix.Project

  def project do
    [
      app: :app_a,
      version: "0.1.0",
      deps: [
        {:user_dep, path: "../user_dep"},
        {:struct_dep, path: "../struct_dep"}
      ]
    ]
  end
end
