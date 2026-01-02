if Code.ensure_loaded?(Ecto) do
  defmodule Pgvector.Ecto.Query do
    @moduledoc """
    Distance functions for Ecto
    """

    @doc """
    Returns the L2 distance
    """
    defmacro l2_distance(left, right) do
      quote do
        fragment("(? <-> ?)", unquote(left), unquote(right))
      end
    end

    @doc """
    Returns the negative inner product
    """
    defmacro max_inner_product(left, right) do
      quote do
        fragment("(? <#> ?)", unquote(left), unquote(right))
      end
    end

    @doc """
    Returns the cosine distance
    """
    defmacro cosine_distance(left, right) do
      quote do
        fragment("(? <=> ?)", unquote(left), unquote(right))
      end
    end

    @doc """
    Returns the L1 distance
    """
    defmacro l1_distance(left, right) do
      quote do
        fragment("(? <+> ?)", unquote(left), unquote(right))
      end
    end

    @doc """
    Returns the Hamming distance
    """
    defmacro hamming_distance(left, right) do
      quote do
        fragment("(? <~> ?)", unquote(left), unquote(right))
      end
    end

    @doc """
    Returns the Jaccard distance
    """
    defmacro jaccard_distance(left, right) do
      quote do
        fragment("(? <%> ?)", unquote(left), unquote(right))
      end
    end

    @doc """
    Array overlap operator for label-based filtering (pgvectorscale)

    Used to filter vectors by labels before distance calculation.

    Note: Label columns must be created as `smallint[]` in PostgreSQL for pgvectorscale.
    In your migration: `add :labels, {:array, :smallint}`
    In your schema: `field :labels, {:array, :integer}`

    ## Examples

        # Find items with labels 1 OR 3
        from i in Item,
        where: label_overlap(i.labels, ^[1, 3]),
        order_by: l2_distance(i.embedding, ^query_vector)
    """
    defmacro label_overlap(left, right) do
      quote do
        fragment("(? && ?)", unquote(left), unquote(right))
      end
    end

    @doc """
    Creates a DISKANN index for pgvectorscale

    ## Examples

        # Basic vector index
        create_diskann_index("items", "embedding", "vector_cosine_ops")

        # Index with label filtering
        create_diskann_index("items", "embedding", "vector_cosine_ops", labels: "labels")
    """
    def create_diskann_index(table, column, ops, opts \\ []) do
      labels_column = Keyword.get(opts, :labels)

      if labels_column do
        "CREATE INDEX ON #{table} USING diskann (#{column} #{ops}, #{labels_column})"
      else
        "CREATE INDEX ON #{table} USING diskann (#{column} #{ops})"
      end
    end
  end
end
