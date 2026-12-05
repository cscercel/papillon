defmodule Papillon.Fit do
  alias Papillon.Accounts.{Scope, User}

  def parse_fit(%Scope{user: %User{}}, binary, filename) when is_binary(binary) do
    url = Application.fetch_env!(:papillon, :fit_url)
    code = Application.fetch_env!(:papillon, :upload_code)

    response =
      Req.post(url,
        headers: [{"x-upload-code", code}],
        form_multipart: [
          file: {binary, filename: filename, content_type: "application/octet-stream"}
        ],
        receive_timeout: 30_000
      )

    case response do
      {:ok, %{status: 200, body: body}} -> {:ok, body}
      {:ok, %{status: status, body: body}} -> {:error, {:fit_status, status, body}}
      {:error, reason} -> {:error, {:fit_unreachable, reason}}
    end
  end
end
