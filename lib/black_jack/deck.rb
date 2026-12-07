# frozen_string_literal: true

module BlackJack
  # Колода карт. Владеет состоянием колоды вместо глобального состояния Card.
  class Deck
    class << self
      # Полная колода: 52 уникальные карты, перемешанные.
      def full_deck
        cards = Card::SUITS.product(Card::RANKS).map do |suit, rank|
          Card.new(suit: suit, rank: rank)
        end
        cards.shuffle
      end
    end

    attr_reader :cards

    def initialize(cards = self.class.full_deck)
      # dup — чтобы draw не мутировал массив, переданный извне.
      @cards = cards.dup
    end

    # Раздать count карт. При исчерпании колода перетасовывается и раздаётся дальше.
    def draw(count = 1)
      Array.new(count) { draw_one }
    end

    def empty?
      @cards.empty?
    end

    private

    def draw_one
      reshuffle if @cards.empty?
      @cards.shift
    end

    def reshuffle
      @cards = self.class.full_deck
    end
  end
end
