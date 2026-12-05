defmodule Papillon.Fit do
  @moduledoc "Client for Fit parsing API in Python."

  def parse_fit(path, filename) do
    url = Application.fetch_env!(:papillon, :fit_url)
    code = Application.fetch_env!(:papillon, :upload_code)

    response =
      Req.post(url,
        headers: [{"x-upload-code", code}],
        form_multipart: [
          file: {File.read!(path), filename: filename, content_type: "application/octet-stream"}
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
