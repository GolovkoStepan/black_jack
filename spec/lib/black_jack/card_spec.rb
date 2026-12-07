# frozen_string_literal: true

RSpec.describe BlackJack::Card do
  let(:ace_card)   { described_class.new(suit: '♠', rank: 'A') }
  let(:king_card)  { described_class.new(suit: '♠', rank: 'K') }
  let(:queen_card) { described_class.new(suit: '♥', rank: 'Q') }
  let(:jack_card)  { described_class.new(suit: '♦', rank: 'J') }
  let(:num_card)   { described_class.new(suit: '♣', rank: '5') }
  let(:ten_card)   { described_class.new(suit: '♠', rank: '10') }
  let(:nine_card)  { described_class.new(suit: '♥', rank: '9') }

  describe '.RANKS_NUMS' do
    it 'contains numeric ranks from 2 to 10' do
      expected = %w[2 3 4 5 6 7 8 9 10]
      expect(described_class::RANKS_NUMS).to eq(expected)
    end
  end

  describe '.RANKS_LETTERS' do
    it 'contains face card ranks' do
      expect(described_class::RANKS_LETTERS).to eq(%w[J Q K])
    end
  end

  describe '.RANKS_ACE' do
    it 'equals A' do
      expect(described_class::RANKS_ACE).to eq('A')
    end
  end

  describe '.RANKS' do
    it 'contains all ranks' do
      expected = %w[2 3 4 5 6 7 8 9 10 J Q K A]
      expect(described_class::RANKS).to eq(expected)
    end

    it 'is frozen' do
      expect(described_class::RANKS).to be_frozen
    end
  end

  describe '.SUITS' do
    it 'contains all suits' do
      expected = %w[♠ ♣ ♥ ♦]
      expect(described_class::SUITS).to eq(expected)
    end
  end

  describe '#initialize' do
    it 'sets the suit' do
      expect(ace_card.suit).to eq('♠')
    end

    it 'sets the rank' do
      expect(ace_card.rank).to eq('A')
    end

    it 'creates a card with any suit and rank' do
      card = described_class.new(suit: '♦', rank: '7')
      expect(card.suit).to eq('♦')
      expect(card.rank).to eq('7')
    end
  end

  describe '#value' do
    it 'values numeric cards at their face value' do
      expect(num_card.value).to eq(5)
      expect(nine_card.value).to eq(9)
      expect(ten_card.value).to eq(10)
    end

    it 'values face cards at 10' do
      expect(king_card.value).to eq(10)
      expect(queen_card.value).to eq(10)
      expect(jack_card.value).to eq(10)
    end

    it 'values ace at 11' do
      expect(ace_card.value).to eq(11)
    end
  end

  describe '#format_card' do
    it 'returns a formatted ASCII card representation' do
      formatted = ace_card.format_card
      expect(formatted).to include('┌─────────┐')
      expect(formatted).to include('└─────────┘')
      expect(formatted).to include('A')
      expect(formatted).to include('♠')
    end

    it 'returns a formatted card with numeric rank' do
      formatted = num_card.format_card
      expect(formatted).to include('5')
      expect(formatted).to include('♣')
    end

    it 'returns a formatted card with face rank' do
      formatted = king_card.format_card
      expect(formatted).to include('K')
      expect(formatted).to include('♠')
    end

    it 'returns a formatted card with 10 rank' do
      formatted = ten_card.format_card
      expect(formatted).to include('10')
      expect(formatted).to include('♠')
    end
  end

  describe '#hidden_card' do
    it 'returns a hidden card representation' do
      hidden = ace_card.hidden_card
      expect(hidden).to include('┌─────────┐')
      expect(hidden).to include('└─────────┘')
      expect(hidden).to include('░')
    end

    it 'does not reveal the rank or suit' do
      hidden = ace_card.hidden_card
      expect(hidden).not_to include('A')
      expect(hidden).not_to include('♠')
    end
  end

  describe '#to_s' do
    it 'returns rank and suit concatenated' do
      expect(ace_card.to_s).to eq('A♠')
    end

    it 'returns rank and suit for numeric cards' do
      expect(num_card.to_s).to eq('5♣')
    end

    it 'returns rank and suit for face cards' do
      expect(king_card.to_s).to eq('K♠')
    end

    it 'returns rank and suit for 10' do
      expect(ten_card.to_s).to eq('10♠')
    end
  end
end
