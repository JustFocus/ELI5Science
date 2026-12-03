# One like (+1) or dislike (-1) per user per article or comment. Separate
# tables (not polymorphic) so each vote has a real foreign key that cascades.
class CreateVotes < ActiveRecord::Migration[8.1]
  def change
    { article_votes: :article, comment_votes: :comment }.each do |table, target|
      create_table table do |t|
        t.references target, null: false, index: false, foreign_key: { on_delete: :cascade }
        t.references :user, null: false, foreign_key: { on_delete: :cascade }
        t.integer :choice, limit: 2, null: false
        t.timestamps
      end
      add_index table, [ :"#{target}_id", :user_id ], unique: true
      add_check_constraint table, "choice IN (-1, 1)", name: "#{table}_choice_like_or_dislike"
    end
  end
end
