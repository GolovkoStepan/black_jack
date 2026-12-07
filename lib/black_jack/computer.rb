# frozen_string_literal: true

require_relative 'common/player'

module BlackJack
  class Computer
    include Common::Player

    def initialize(account)
      @account = account
    end

    # Выбор дилера: добирать карты, пока сумма руки меньше 17, затем стоять.
    # Туз считается за 11, если не перебирает (A+6 = 17), поэтому дилер
    # стоит и на мягком 17 — это описано в README как правило игры.
    def choose_action
      current_score >= 17 ? :skipping : :take_card
    end
  end
end
