# The API's "votes" object for Votable records: like and dislike counts plus
# the viewer's own vote ("like", "dislike" or nil). #preload fetches many
# records with two queries per vote table; #for loads anything not preloaded,
# so a missing preload costs queries but never returns wrong numbers.
class VoteTally
  def initialize(viewer)
    @viewer = viewer
    @tallies = Hash.new { |hash, klass| hash[klass] = {} }
  end

  def preload(records)
    records.group_by(&:class).each do |klass, group|
      ids = group.map(&:id) - @tallies[klass].keys
      load(klass, ids) if ids.any?
    end
    self
  end

  def for(record)
    preload([ record ])
    @tallies[record.class].fetch(record.id)
  end

  private
    def load(klass, ids)
      association = klass.reflect_on_association(:votes)
      key = association.foreign_key
      votes = association.klass.where(key => ids)
      counts = votes.group(key, :choice).count
      mine = @viewer ? votes.where(user: @viewer).pluck(key, :choice).to_h : {}

      ids.each do |id|
        @tallies[klass][id] = {
          likes: counts.fetch([ id, "like" ], 0),
          dislikes: counts.fetch([ id, "dislike" ], 0),
          mine: mine[id]
        }
      end
    end
end
