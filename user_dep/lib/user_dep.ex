defmodule UserDep do
  def make(status) do
    {:ok, %StructDep.Response{status: status}}
  end
end
