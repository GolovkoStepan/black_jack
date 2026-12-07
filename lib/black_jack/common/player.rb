# frozen_string_literal: true

module BlackJack
  module Common
    module Player
      attr_accessor :account

      def add_card(card)
        @cards ||= []
        @cards << card
      end

      def add_cards(new_cards)
        cards.concat(new_cards)
      end

      def cards
        @cards ||= []
      end

      def current_score
        Hand.new(cards).score
      end

      def three_cards_taken?
        cards.count >= 3
      end

      def remove_cards
        @cards = []
      end
    end
  end
end
