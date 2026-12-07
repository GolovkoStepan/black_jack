# frozen_string_literal: true

module BlackJack
  # Набор карт (рука) игрока или дилера.
  # Единая точка подсчёта суммы руки и определения soft/hard.
  class Hand
    def initialize(cards = [])
      @cards = cards
    end

    # Лучшая сумма руки: туз считается за 11, если это не превышает 21, иначе за 1.
    def score
      soft_hand? ? hard_sum + 10 : hard_sum
    end

    # Мягкая рука — есть туз, засчитанный как 11 (например, A+6 = soft 17).
    def soft_hand?
      aces? && hard_sum + 10 <= 21
    end

    def busted?
      score > 21
    end

    private

    # Сумма всех карт, где туз засчитан как 1.
    def hard_sum
      @cards.sum { |card| card.rank == Card::RANKS_ACE ? 1 : card.value }
    end

    def aces?
      @cards.any? { |card| card.rank == Card::RANKS_ACE }
    end
  end
end
