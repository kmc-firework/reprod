defmodule Reprod do
  @moduledoc """
  Documentation for `Reprod`.
  """
  use Ecto.Repo, otp_app: :naboo, adapter: Ecto.Adapters.Postgres
  import Ecto.Query, warn: false


  @type trans_result :: :ok | {:ok, any()} | :error | {:error, any()}
  @spec transact((fun() -> trans_result) | (module() -> trans_result), Keyword.t()) :: trans_result
  def transact(fun, opts \\ []) do
    transaction_result =
      transaction(
        fn repo ->
          lambda_result =
            case Function.info(fun, :arity) do
              {:arity, 0} -> fun.()
              {:arity, 1} -> fun.(repo)
            end

          case lambda_result do
            # plain :ok | :error results are wrapped into a special tuple so we can distinguish
            # them from all other kinds of results
            :ok -> {__MODULE__, :transact, :ok}
            :error -> rollback({__MODULE__, :transact, :error})
            {:ok, result} -> result
            {:error, reason} -> rollback(reason)
          end
        end,
        opts
      )

    # unwrap `:ok | :error` result, leave other results intact
    with {outcome, {__MODULE__, :transact, outcome}} <- transaction_result,
         do: outcome
  end
end
