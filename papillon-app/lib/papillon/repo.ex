defmodule Papillon.Repo do
  use Ecto.Repo,
    otp_app: :papillon,
    adapter: Ecto.Adapters.SQLite3
end
