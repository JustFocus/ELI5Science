module Api
  module V1
    # PUT and DELETE /api/v1/<articles|comments>/:id/vote (docs/api.md). Both
    # respond 200 with the target's fresh "votes" object. Subclasses define
    # #target, the Votable record named by the URL.
    class VotesController < BaseController
      # PUT sets the viewer's vote, replacing a previous one.
      def update
        vote = target.votes.find_or_initialize_by(user: Current.user)
        vote.choice = requested_choice
        vote.save!
        render json: vote_tally.for(target)
      rescue ActiveRecord::RecordNotUnique
        # A concurrent PUT by the same user inserted first; this time we find it.
        retry
      end

      # DELETE clears the viewer's vote; clearing when there is none is fine.
      def destroy
        target.votes.where(user: Current.user).delete_all
        render json: vote_tally.for(target)
      end

      private
        # "like" or "dislike", else nil so validation rejects it (also when it
        # would replace an existing vote). Only strings: the enum would also
        # take 1 and -1.
        def requested_choice
          value = params[:value]
          value if value.is_a?(String) && Vote::CHOICES.key?(value.to_sym)
        end

        # The API calls the field "value"; the column is "choice".
        def render_validation_error(record)
          messages = record.errors[:choice]
          return super if messages.empty?

          render_error :validation_failed, "Value #{messages.first}", :unprocessable_content, { value: messages }
        end
    end
  end
end
