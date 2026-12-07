# frozen_string_literal: true

RSpec.describe BlackJack::Settings do
  describe '.from_env' do
    it 'использует дефолты 100 / 10 при пустом окружении' do
      settings = described_class.from_env({})
      expect(settings.opening_account).to eq(100)
      expect(settings.bet_per_step).to eq(10)
    end

    it 'читает OPENING_ACCOUNT из окружения' do
      settings = described_class.from_env({ 'OPENING_ACCOUNT' => '500' })
      expect(settings.opening_account).to eq(500)
    end

    it 'читает BET_PER_STEP из окружения' do
      settings = described_class.from_env({ 'BET_PER_STEP' => '25' })
      expect(settings.bet_per_step).to eq(25)
    end

    it 'по умолчанию читает ENV' do
      allow(ENV).to receive(:fetch).with('OPENING_ACCOUNT', '100').and_return('7')
      allow(ENV).to receive(:fetch).with('BET_PER_STEP', '10').and_return('2')
      settings = described_class.from_env
      expect(settings.opening_account).to eq(7)
      expect(settings.bet_per_step).to eq(2)
    end

    context 'с невалидными значениями' do
      it 'падает на отрицательном OPENING_ACCOUNT' do
        expect { described_class.from_env({ 'OPENING_ACCOUNT' => '-5' }) }
          .to raise_error(ArgumentError, /OPENING_ACCOUNT.*положительное целое/)
      end

      it 'падает на нулевом BET_PER_STEP' do
        expect { described_class.from_env({ 'BET_PER_STEP' => '0' }) }
          .to raise_error(ArgumentError, /BET_PER_STEP.*положительное целое/)
      end

      it 'падает на отрицательной BET_PER_STEP' do
        expect { described_class.from_env({ 'BET_PER_STEP' => '-10' }) }
          .to raise_error(ArgumentError, /BET_PER_STEP.*положительное целое/)
      end

      it 'падает на нечисловом значении' do
        expect { described_class.from_env({ 'OPENING_ACCOUNT' => 'abc' }) }
          .to raise_error(ArgumentError, /OPENING_ACCOUNT.*целое число/)
      end

      # Без явной базы 10 Integer('010') читает ведущий ноль как восьмеричную
      # запись и возвращает 8, а '0x10' — 16.
      it 'не трактует ведущий ноль как восьмеричную запись' do
        settings = described_class.from_env({ 'BET_PER_STEP' => '010' })
        expect(settings.bet_per_step).to eq(10)
      end

      it 'не принимает шестнадцатеричный префикс' do
        expect { described_class.from_env({ 'OPENING_ACCOUNT' => '0x10' }) }
          .to raise_error(ArgumentError, /OPENING_ACCOUNT.*целое число/)
      end
    end
  end
end
