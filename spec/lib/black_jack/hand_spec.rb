# frozen_string_literal: true

RSpec.describe BlackJack::Hand do
  let(:ace_card)   { BlackJack::Card.new(suit: '♠', rank: 'A') }
  let(:ace2_card)  { BlackJack::Card.new(suit: '♥', rank: 'A') }
  let(:king_card)  { BlackJack::Card.new(suit: '♠', rank: 'K') }
  let(:queen_card) { BlackJack::Card.new(suit: '♥', rank: 'Q') }
  let(:jack_card)  { BlackJack::Card.new(suit: '♦', rank: 'J') }
  let(:num_card)   { BlackJack::Card.new(suit: '♣', rank: '5') }
  let(:six_card)   { BlackJack::Card.new(suit: '♣', rank: '6') }
  let(:ten_card)   { BlackJack::Card.new(suit: '♠', rank: '10') }
  let(:nine_card)  { BlackJack::Card.new(suit: '♥', rank: '9') }

  def hand_of(*cards)
    described_class.new(cards)
  end

  describe '#score' do
    context 'with numeric cards' do
      it 'returns correct sum for a single card' do
        expect(hand_of(num_card).score).to eq(5)
      end

      it 'returns correct sum for two numeric cards' do
        expect(hand_of(num_card, nine_card).score).to eq(14)
      end

      it 'returns correct sum for a 10 card' do
        expect(hand_of(ten_card).score).to eq(10)
      end
    end

    context 'with face cards' do
      it 'values face cards at 10' do
        expect(hand_of(king_card).score).to eq(10)
        expect(hand_of(queen_card).score).to eq(10)
        expect(hand_of(jack_card).score).to eq(10)
      end

      it 'returns correct sum for multiple face cards' do
        expect(hand_of(king_card, queen_card, jack_card).score).to eq(30)
      end

      it 'returns correct sum for mixed face and numeric cards' do
        expect(hand_of(num_card, king_card).score).to eq(15)
      end
    end

    context 'with ace cards' do
      it 'values ace as 11 when it does not bust' do
        expect(hand_of(ace_card, num_card).score).to eq(16)
      end

      it 'values ace as 1 when it would bust' do
        expect(hand_of(ace_card, king_card, queen_card).score).to eq(21)
      end

      it 'values two aces as 12 (11 + 1)' do
        expect(hand_of(ace_card, ace2_card).score).to eq(12)
      end

      it 'values ace and king as 21 (blackjack)' do
        expect(hand_of(ace_card, king_card).score).to eq(21)
      end

      it 'values ace, ace, and king as 12 (11 + 1 + 10)' do
        expect(hand_of(ace_card, ace2_card, king_card).score).to eq(12)
      end
    end

    context 'with empty hand' do
      it 'returns 0' do
        expect(described_class.new.score).to eq(0)
      end
    end

    context 'with mixed cards' do
      it 'correctly calculates sum with aces, face cards, and numbers' do
        expect(hand_of(ace_card, ace2_card, king_card, queen_card, num_card).score).to eq(27)
      end
    end
  end

  describe '#soft_hand?' do
    it 'A+6 -> true (туз засчитан как 11)' do
      expect(hand_of(ace_card, six_card).soft_hand?).to be(true) # soft 17
    end

    it 'A+6+10 -> false (туз вынужден считаться как 1)' do
      expect(hand_of(ace_card, six_card, ten_card).soft_hand?).to be(false) # жёсткие 17
    end

    it 'A+A -> true (один туз как 11, второй как 1)' do
      expect(hand_of(ace_card, ace2_card).soft_hand?).to be(true) # 12
    end

    it 'рука без тузов -> false' do
      expect(hand_of(king_card, queen_card).soft_hand?).to be(false)
    end

    it 'пустая рука -> false' do
      expect(described_class.new.soft_hand?).to be(false)
    end
  end

  describe '#busted?' do
    it 'false при сумме 21' do
      expect(hand_of(ace_card, king_card).busted?).to be(false)
    end

    it 'true при сумме больше 21' do
      expect(hand_of(king_card, queen_card, num_card).busted?).to be(true) # 25
    end
  end
end
