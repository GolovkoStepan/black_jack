# frozen_string_literal: true

RSpec.describe BlackJack::ResultCalculator do
  subject(:calculator) { described_class.new }

  describe '.call' do
    it 'делегрует экземплярному вызову' do
      expect(described_class.call(20, 18)).to eq(:user)
    end
  end

  describe '#call' do
    context 'когда оба перебрали' do
      it 'возвращает :double_bust' do
        expect(calculator.call(24, 25)).to eq(:double_bust)
      end
    end

    context 'когда у игрока перебор' do
      it 'возвращает :comp' do
        expect(calculator.call(24, 18)).to eq(:comp)
      end
    end

    context 'когда у дилера перебор' do
      it 'возвращает :user' do
        expect(calculator.call(18, 25)).to eq(:user)
      end
    end

    context 'когда у игрока сумма больше' do
      it 'возвращает :user' do
        expect(calculator.call(20, 18)).to eq(:user)
      end
    end

    context 'когда у дилера сумма больше' do
      it 'возвращает :comp' do
        expect(calculator.call(18, 20)).to eq(:comp)
      end
    end

    context 'когда суммы равны' do
      it 'возвращает :dead_heat' do
        expect(calculator.call(18, 18)).to eq(:dead_heat)
      end

      it 'возвращает :dead_heat при 21' do
        expect(calculator.call(21, 21)).to eq(:dead_heat)
      end
    end
  end
end
