defmodule PapillonWeb.SwimLive.Upload do
  use PapillonWeb, :live_view

  alias Papillon.Fit

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>Upload a swim</.header>

      <form id="upload-form" phx-submit="upload" phx-change="validate">
        <.live_file_input upload={@uploads.fit_file} />

        <p :for={err <- upload_errors(@uploads.fit_file)} class="text-error">
          {error_to_string(err)}
        </p>

        <div :for={entry <- @uploads.fit_file.entries}>
          {entry.client_name}
          <progress value={entry.progress} max="100">{entry.progress}%</progress>
          <p :for={err <- upload_errors(@uploads.fit_file, entry)} class="text-error">
            {error_to_string(err)}
          </p>
        </div>

        <.button phx-disable-with="Importing..." disabled={@uploads.fit_file.entries == []}>
          Import
        </.button>
      </form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     allow_upload(socket, :fit_file,
       accept: ~w(.fit),
       max_entries: 1,
       max_file_size: 10_000_000
     )}
  end

  @impl true
  def handle_event("validate", _params, socket), do: {:noreply, socket}

  def handle_event("upload", _params, socket) do
    scope = socket.assigns.current_scope

    results =
      consume_uploaded_entries(socket, :fit_file, fn %{path: path}, entry ->
        {:ok, Fit.parse_fit(scope, File.read!(path), entry.client_name)}
      end)

    case results do
      [{:ok, data}] ->
        case Papillon.Swims.import_fit(scope, data) do
          {:ok, _session} ->
            {:noreply,
             socket
             |> put_flash(:info, "Swim imported!")
             |> push_navigate(to: ~p"/")}

          {:error, %Ecto.Changeset{} = changeset} ->
            msg =
              if duplicate?(changeset),
                do: "You've already imported this swim",
                else: "Could not save that swim"

            {:noreply, put_flash(socket, :error, msg)}

          {:error, :unexpected_payload} ->
            {:noreply, put_flash(socket, :error, "The feeder returned something unexpected")}
        end
    end
  end

  defp error_to_string(:too_large), do: "File is too large"
  defp error_to_string(:not_accepted), do: "Only .fit files are accepted"
  defp error_to_string(:too_many_files), do: "One file at a time"

  defp duplicate?(%Ecto.Changeset{errors: errors}) do
    case Keyword.get(errors, :ended_at) do
      {_msg, opts} -> opts[:constraint] == :unique
      nil -> false
    end
  end
end
