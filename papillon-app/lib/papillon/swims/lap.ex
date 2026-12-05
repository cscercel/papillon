defmodule Papillon.Swims.Lap do
  use Ecto.Schema
  import Ecto.Changeset

  @fields ~w(lap_index ended_at swim_stroke num_lengths total_distance total_elapsed_time
             total_calories total_strokes avg_swolf avg_heart_rate max_heart_rate avg_cadence)a

  schema "swim_laps" do
    belongs_to :session, Papillon.Swims.Session, foreign_key: :swim_session_id

    field :lap_index, :integer
    field :ended_at, :utc_datetime
    field :swim_stroke, :string
    field :num_lengths, :integer
    field :total_distance, :float
    field :total_elapsed_time, :float
    field :total_calories, :integer
    field :total_strokes, :integer
    field :avg_swolf, :integer
    field :avg_heart_rate, :integer
    field :max_heart_rate, :integer
    field :avg_cadence, :integer

    timestamps(type: :utc_datetime, updated_at: false)
  end

  def changeset(lap, attrs) do
    lap
    |> cast(attrs, @fields)
    |> validate_required([:lap_index, :ended_at, :total_elapsed_time])
  end
end
