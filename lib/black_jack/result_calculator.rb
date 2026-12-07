# frozen_string_literal: true

module BlackJack
  # Чистая функция: рука игрока и рука дилера -> исход раунда.
  class ResultCalculator
    USER        = :user
    COMP        = :comp
    DEAD_HEAT   = :dead_heat
    DOUBLE_BUST = :double_bust

    class << self
      def call(user_score, comp_score)
        new.call(user_score, comp_score)
      end
    end

    def call(user_score, comp_score)
      return DOUBLE_BUST if comp_score > 21 && user_score > 21
      return COMP if user_score > 21 || (comp_score > user_score && comp_score <= 21)
      return USER if comp_score > 21 || (user_score > comp_score && user_score <= 21)

      DEAD_HEAT
    end
  end
end
