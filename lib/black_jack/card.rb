# frozen_string_literal: true

module BlackJack
  # Playing card model
  class Card
    RANKS_NUMS    = %w[2 3 4 5 6 7 8 9 10].freeze
    RANKS_LETTERS = %w[J Q K].freeze
    RANKS_ACE     = 'A'

    RANKS = ((RANKS_NUMS + RANKS_LETTERS) << RANKS_ACE).freeze
    SUITS = %w[♠ ♣ ♥ ♦].freeze

    attr_reader :rank, :suit

    def initialize(suit:, rank:)
      @suit = suit
      @rank = rank
    end

    # Стоимость карты: 2..10 — номинал, J/Q/K — 10, туз — 11.
    def value
      case @rank
      when RANKS_ACE then 11
      when *RANKS_LETTERS then 10
      else @rank.to_i
      end
    end

    def format_card
      format(<<~ASCII, @rank.ljust(2), @suit, @rank)
        ┌─────────┐
        │%2s       │
        │         │
        │         │
        │    %s    │
        │         │
        │         │
        │       %2s│
        └─────────┘
      ASCII
    end

    def hidden_card
      <<~ASCII
        ┌─────────┐
        │░░░░░░░░░│
        │░░░░░░░░░│
        │░░░░░░░░░│
        │░░░░░░░░░│
        │░░░░░░░░░│
        │░░░░░░░░░│
        │░░░░░░░░░│
        └─────────┘
      ASCII
    end

    def to_s
      "#{@rank}#{@suit}"
    end
  end
end
