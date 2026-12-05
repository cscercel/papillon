defmodule Papillon.Swims.Session do
  use Ecto.Schema
  import Ecto.Changeset

  @fields ~w(ended_at sport sub_sport total_distance total_elapsed_time total_calories
             num_laps total_strokes avg_swolf avg_heart_rate max_heart_rate avg_cadence
             enhanced_avg_speed enhanced_max_speed)a

  schema "swim_sessions" do
    belongs_to :user, Papillon.Accounts.User
    has_many :laps, Papillon.Swims.Lap, foreign_key: :swim_session_id

    field :ended_at, :utc_datetime
    field :sport, :string
    field :sub_sport, :string
    field :total_distance, :float
    field :total_elapsed_time, :float
    field :total_calories, :integer
    field :num_laps, :integer
    field :total_strokes, :integer
    field :avg_swolf, :integer
    field :avg_heart_rate, :integer
    field :max_heart_rate, :integer
    field :avg_cadence, :integer
    field :enhanced_avg_speed, :float
    field :enhanced_max_speed, :float

    timestamps(type: :utc_datetime)
  end

  def changeset(session, attrs) do
    session
    |> cast(attrs, @fields)
    |> validate_required([:ended_at, :total_distance, :total_elapsed_time])
    |> cast_assoc(:laps, required: true)
    |> unique_constraint([:user_id, :ended_at], error_key: :ended_at)
  end
end
