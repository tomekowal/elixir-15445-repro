defmodule UserDep.MixProject do
  use Mix.Project

  def project do
    [
      app: :user_dep,
      version: "0.1.0",
      deps: [{:struct_dep, path: "../struct_dep", optional: true}]
    ]
  end
end
