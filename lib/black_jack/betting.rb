# frozen_string_literal: true

module BlackJack
  # Ставки и пот раунда.
  class Betting
    attr_reader :pot

    def initialize(bet_per_step:)
      @bet_per_step = bet_per_step
      @pot = 0
    end

    # Собрать ставки игроков в пот.
    def place(user, comp)
      user.account -= @bet_per_step
      comp.account -= @bet_per_step
      @pot += @bet_per_step * 2
    end

    # Распределить пот по итогам раунда.
    # :double_bust (оба перебрали) — пот не распределяется и переносится в следующий раунд.
    def settle(winner, user, comp)
      case winner
      when :user
        user.account += pot
        @pot = 0
      when :comp
        comp.account += pot
        @pot = 0
      when :dead_heat
        user.account += pot / 2
        comp.account += pot / 2
        @pot = 0
      end
    end
  end
end
