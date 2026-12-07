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
    # Каждый ставит фиксированную сумму, ограниченную его счётом: иначе при
    # ставке, не делящей счёт нацело, счёт уходит в минус и банкротство не наступает.
    def place(user, comp)
      @user_bet = [@bet_per_step, user.account].min
      @comp_bet = [@bet_per_step, comp.account].min
      user.account -= @user_bet
      comp.account -= @comp_bet
      @pot += @user_bet + @comp_bet
    end

    # Распределить пот по итогам раунда.
    # :double_bust (оба перебрали) — ставки возвращаются игрокам (settle_draw):
    # победителя нет, пот между раундами не переносится.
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
      when :double_bust
        settle_draw(user, comp)
      end
    end

    # Вернуть ставки игрокам при обоюдном переборе.
    def settle_draw(user, comp)
      user.account += @user_bet
      comp.account += @comp_bet
      @pot = 0
    end
  end
end
