# frozen_string_literal: true

module BlackJack
  # Ставки и пот раунда.
  class Betting
    attr_reader :pot

    def initialize(bet_per_step:)
      @bet_per_step = bet_per_step
      @pot = 0
      # Ноль, а не nil: settle без place не должен падать.
      @user_bet = 0
      @comp_bet = 0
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
    # :dead_heat (ничья) и :double_bust (обоюдный перебор) — победителя нет:
    # каждый игрок получает обратно свою фактическую ставку.
    def settle(winner, user, comp)
      case winner
      when :user
        user.account += pot
        @pot = 0
      when :comp
        comp.account += pot
        @pot = 0
      when :dead_heat, :double_bust
        return_stakes(user, comp)
      end
    end

    private

    # Вернуть игрокам фактические ставки: при ничьей и обоюдном переборе
    # никто не выиграл и не проиграл, пот обнуляется.
    def return_stakes(user, comp)
      user.account += @user_bet
      comp.account += @comp_bet
      @pot = 0
    end
  end
end
