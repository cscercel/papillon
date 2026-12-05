defmodule Papillon.Swims do
  alias Papillon.Repo
  alias Papillon.Accounts.Scope
  alias Papillon.Swims.Session

  def import_fit(%Scope{user: user}, %{"session_mesgs" => [session], "lap_mesgs" => laps})
      when is_list(laps) do
    laps =
      laps
      |> Enum.with_index()
      |> Enum.map(fn {lap, index} ->
        lap |> with_ended_at() |> Map.put("lap_index", index)
      end)

    attrs = session |> with_ended_at() |> Map.put("laps", laps)

    %Session{user_id: user.id}
    |> Session.changeset(attrs)
    |> Repo.insert()
  end

  def import_fit(_scope, _data), do: {:error, :unexpected_payload}

  defp with_ended_at(%{"timestamp" => ts} = mesg), do: Map.put(mesg, "ended_at", ts)
  defp with_ended_at(mesg), do: mesg
end
