class AddAnnotationsCountAndWordCountToArticles < ActiveRecord::Migration[8.1]
  def up
    add_column :articles, :annotations_count, :integer, null: false, default: 0
    execute <<~SQL
      UPDATE articles
      SET annotations_count = (SELECT COUNT(*) FROM annotations WHERE annotations.article_id = articles.id)
    SQL

    # Runs of non-whitespace in body: each run becomes one "x" in the first
    # term and disappears in the second, so the difference is the run count.
    # Generated, so it holds for every write path (articles are immutable anyway).
    add_column :articles, :word_count, :virtual, type: :integer, stored: true,
      as: "length(regexp_replace(body, '\\S+', 'x', 'g')) - length(regexp_replace(body, '\\S+', '', 'g'))"
  end

  def down
    remove_column :articles, :word_count
    remove_column :articles, :annotations_count
  end
end
