# frozen_string_literal: true

RSpec.describe BlackJack::Deck do
  describe '.full_deck' do
    it 'содержит 52 карты' do
      expect(described_class.full_deck.count).to eq(52)
    end

    it 'содержит все комбинации мастей и рангов' do
      cards = described_class.full_deck
      expect(cards.map(&:rank).uniq).to match_array(BlackJack::Card::RANKS)
      expect(cards.map(&:suit).uniq).to match_array(BlackJack::Card::SUITS)
    end

    it 'перемешана: порядок не детерминированный' do
      ordered = BlackJack::Card::SUITS.product(BlackJack::Card::RANKS)
      actual = described_class.full_deck.map { |card| [card.suit, card.rank] }
      expect(actual).not_to eq(ordered)
    end
  end

  describe '#initialize' do
    it 'по умолчанию содержит полную колоду из 52 карт' do
      expect(described_class.new.cards.count).to eq(52)
    end

    it 'принимает произвольный список карт' do
      cards = [BlackJack::Card.new(suit: '♠', rank: 'A')]
      expect(described_class.new(cards).cards).to eq(cards)
    end

    it 'не мутирует переданный массив' do
      original = [BlackJack::Card.new(suit: '♠', rank: 'A')]
      described_class.new(original).draw
      expect(original.count).to eq(1)
    end
  end

  describe '#draw' do
    let(:deck) { described_class.new }

    it 'по умолчанию раздаёт одну карту' do
      expect(deck.draw.count).to eq(1)
    end

    it 'раздаёт запрошенное количество карт' do
      expect(deck.draw(2).count).to eq(2)
      expect(deck.draw(5).count).to eq(5)
    end

    it 'уменьшает размер колоды' do
      expect { deck.draw }.to change { deck.cards.count }.by(-1)
    end

    it 'раздаёт разные карты при последовательных вызовах' do
      card1 = deck.draw.first
      card2 = deck.draw.first
      expect(card1).not_to eq(card2)
    end

    it 'раздаёт карты из полной колоды' do
      expect(deck.draw(3)).to all(be_a(BlackJack::Card))
    end
  end

  describe '#empty?' do
    it 'в начале игры — false' do
      expect(described_class.new).not_to be_empty
    end

    it 'true после раздачи всех карт' do
      deck = described_class.new([BlackJack::Card.new(suit: '♠', rank: '5')])
      deck.draw
      expect(deck).to be_empty
    end
  end

  context 'исчерпанная колода' do
    it 'перетасовывается и продолжает раздавать' do
      deck = described_class.new([BlackJack::Card.new(suit: '♠', rank: '5')])
      deck.draw
      expect(deck).to be_empty

      cards = deck.draw(3)
      expect(cards.count).to eq(3)
      expect(cards).to all(be_a(BlackJack::Card))
      expect(deck.cards.count).to eq(49)
    end

    it 'перетасованная колода содержит полную колоду минус розданные карты' do
      deck = described_class.new([])
      deck.draw(1)
      expect(deck.cards.count).to eq(51)
    end
  end
end
