defmodule Papillon.Repo.Migrations.CreateSwimSessionsAndLaps do
  use Ecto.Migration

  def change do
    create table(:swim_sessions) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :ended_at, :utc_datetime, null: false
      add :sport, :string
      add :sub_sport, :string
      add :total_distance, :float
      add :total_elapsed_time, :float
      add :total_calories, :integer
      add :num_laps, :integer
      add :total_strokes, :integer
      add :avg_swolf, :integer
      add :avg_heart_rate, :integer
      add :max_heart_rate, :integer
      add :avg_cadence, :integer
      add :enhanced_avg_speed, :float
      add :enhanced_max_speed, :float

      timestamps(type: :utc_datetime)
    end

    create unique_index(:swim_sessions, [:user_id, :ended_at])

    create table(:swim_laps) do
      add :swim_session_id, references(:swim_sessions, on_delete: :delete_all), null: false
      add :lap_index, :integer, null: false
      add :ended_at, :utc_datetime, null: false
      add :swim_stroke, :string
      add :num_lengths, :integer
      add :total_distance, :float
      add :total_elapsed_time, :float
      add :total_calories, :integer
      add :total_strokes, :integer
      add :avg_swolf, :integer
      add :avg_heart_rate, :integer
      add :max_heart_rate, :integer
      add :avg_cadence, :integer

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create unique_index(:swim_laps, [:swim_session_id, :lap_index])
  end
end
