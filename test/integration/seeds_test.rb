require "test_helper"

class SeedsTest < ActiveSupport::TestCase
  def seed
    load Rails.root.join("db/seeds.rb")
  end

  test "db:seed is idempotent and creates the legacy content" do
    User.destroy_all
    2.times { seed }

    assert_equal %w[AstroAmara BioChemBea CSPro ClimateCal EngineerGuy GeoGabe MarineMaya NeuroNadia QuarkQuinn TheRocketeer guest_user].sort,
      User.pluck(:username).sort
    assert User.guest.authenticate("guestguest")
    assert_not User.find_by!(username: "EngineerGuy").authenticate("engiguy"), "persona accounts must not keep their public legacy passwords"

    assert_equal 18, Article.count
    assert_equal 59, Annotation.count
    assert_equal 35, Improvement.count
    assert_equal 59, Comment.count
    assert_equal 114, ArticleVote.count
    assert_equal 113, CommentVote.count
  end

  test "re-seeding changes no records" do
    User.destroy_all
    seed
    snapshot = [ User, Article, Annotation, Improvement, Comment, ArticleVote, CommentVote ].to_h { |m| [ m, m.order(:id).pluck(:id, :updated_at) ] }
    seed
    assert_equal snapshot, snapshot.to_h { |m, _| [ m, m.order(:id).pluck(:id, :updated_at) ] }
  end

  test "every seeded record is valid and linked by association" do
    User.destroy_all
    seed

    assert_equal 18, Article.joins(:user).count
    [ Article, Annotation, Improvement, Comment, ArticleVote, CommentVote ].each do |model|
      model.find_each { |record| assert record.valid?, "#{model} #{record.id}: #{record.errors.full_messages.to_sentence}" }
    end
    assert_equal 4, Article.find_by!(title: "Rocket Engines").annotations.count
    assert_equal "Oberth effect", utf16_slice(Article.find_by!(title: "Rocket Engines"), 994, 13)
    assert_equal "IEEE", utf16_slice(Article.find_by!(title: "Electrical Engineering"), 1303, 4)

    higgs = Article.find_by!(title: "The Higgs Boson")
    assert_equal [ "the Higgs field, which fills all of space", "about one percent of the total", "125 GeV" ],
      higgs.annotations.map { |a| utf16_slice(higgs, a.selection_start, a.selection_length) }
  end

  test "votes come from personas, never the guest, and newer articles are backdated below the 2016 ones" do
    User.destroy_all
    seed

    assert_not ArticleVote.exists?(user: User.guest)
    assert_not CommentVote.exists?(user: User.guest)
    assert_equal [ 0, 5 ], %w[like dislike].map { |choice| Comment.find_by!(body: "First.").votes.where(choice:).count }

    newest = Article.order(created_at: :desc, id: :desc).limit(7).pluck(:title)
    assert_equal "Black Holes", newest.last
    [ Annotation, Improvement, Comment ].each { |model| assert model.where("created_at > ?", Time.current).none? }
  end

  test "cover images are served from public/seed-images, and re-seeding repoints moved ones" do
    User.destroy_all
    seed

    assert_empty Article.where(image_link: nil).pluck(:title), "every seed article has a cover"
    links = Article.pluck(:image_link)
    links.each do |link|
      assert_match %r{\A/seed-images/[a-z0-9-]+\.(jpg|png)\z}, link
      assert Rails.public_path.join(link.delete_prefix("/")).file?, "#{link} is missing from public/"
    end

    # Every shipped cover is used and has a license entry (public domain or CC0 only).
    files = Rails.public_path.join("seed-images").children.map { |path| "/seed-images/#{path.basename}" }
    assert_equal links.sort, files.sort
    credits = Rails.root.join("docs/image-credits.md").read
    files.each { |file| assert_includes credits, "`#{File.basename(file)}`", "#{file} is not credited" }

    rocket = Article.find_by!(title: "Rocket Engines")
    rocket.update!(image_link: "https://res.cloudinary.com/eli5ience/image/upload/old.jpg")
    seed
    assert_equal "/seed-images/rocket-engines.jpg", rocket.reload.image_link
  end

  private

  def utf16_slice(article, start, length)
    article.body.encode("UTF-16LE").byteslice(start * 2, length * 2).force_encoding("UTF-16LE").encode("UTF-8")
  end
end
