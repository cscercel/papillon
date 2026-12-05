defmodule PapillonWeb.PageController do
  use PapillonWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
