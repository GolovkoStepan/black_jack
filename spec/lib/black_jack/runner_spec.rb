# frozen_string_literal: true

RSpec.describe BlackJack::Runner do
  let(:console) { FakeConsole.new }
  let(:settings) { BlackJack::Settings.new(opening_account: 100, bet_per_step: 10) }
  let(:user) { BlackJack::User.new(100) }
  let(:comp) { BlackJack::Computer.new(100) }
  let(:runner) { described_class.new(settings: settings, console: console, user: user, comp: comp) }

  describe '#initialize' do
    it 'создает игрока со стартовым счетом из настроек' do
      expect(described_class.new(settings: settings, console: console).user.account).to eq(100)
    end

    it 'создает дилера со стартовым счетом из настроек' do
      expect(described_class.new(settings: settings, console: console).comp.account).to eq(100)
    end

    it 'пот пуст в начале игры' do
      expect(runner.betting.pot).to eq(0)
    end
  end

  describe '#start' do
    # Исход раунда подменяем, чтобы счета после раунда были детерминированными.
    before do
      allow(BlackJack::ResultCalculator).to receive(:call).and_return(:user)
    end

    context 'один раунд' do
      before do
        console.queue_select(:open_cards)
        console.queue_yes(false)
        runner.start
      end

      it 'собирает ставки с игроков' do
        expect(console.output).to include('=== Банк: $20')
      end

      it 'выплачивает победителю пот' do
        # 100 - ставка 10 + выигрыш 20
        expect(user.account).to eq(110)
      end

      it 'выводит результат раунда' do
        expect(console.output).to include('Игрок выиграл!')
      end

      it 'спрашивает, хочет ли игрок продолжить' do
        expect(console.yes_requests).to eq(['Вы хотите продолжить?'])
      end

      it 'завершается после ответа «нет»' do
        # Ставка взята один раз: 100 - 10 + 20 = 110, а не 120.
        expect(user.account).to eq(110)
      end
    end

    context 'несколько раундов' do
      before do
        console.queue_select(:open_cards, :open_cards)
        console.queue_yes(true, false)
        runner.start
      end

      it 'играет столько раундов, сколько хочет игрок' do
        # Два раунда: (100 - 10 + 20) - 10 + 20 = 120
        expect(user.account).to eq(120)
      end
    end

    context 'банкротство игрока' do
      let(:user) { BlackJack::User.new(10) }

      before do
        # Дилер выигрывает pot — счет игрока остается нулевым.
        allow(BlackJack::ResultCalculator).to receive(:call).and_return(:comp)
        console.queue_select(:open_cards)
        runner.start
      end

      it 'завершает игру с сообщением' do
        expect(console.output).to include('У вас закончились деньги. Вы не можете больше играть!')
      end

      it 'не задает вопрос «продолжить?»' do
        expect(console.yes_requests).to be_empty
      end
    end

    context 'банкротство дилера' do
      let(:comp) { BlackJack::Computer.new(10) }

      before do
        console.queue_select(:open_cards)
        runner.start
      end

      it 'завершает игру с сообщением' do
        expect(console.output).to include('У диллера закончились деньги. Он не может больше играть!')
      end
    end

    # Регрессия: дилер доигрывает руку после открытия игрока,
    # и исход считается по его финальной руке.
    context 'исход после доигрывания дилера' do
      it 'пересчитывает исход по руке дилера, добравшей карту' do
        # Игрок K+6 = 16 открывает; дилер 5+6 = 11 добирает 10 -> 21. Дилер выигрывает.
        cards = %w[K 6 5 6 10].map { |rank| BlackJack::Card.new(suit: '♠', rank: rank) }
        deck = BlackJack::Deck.new(cards)
        allow(BlackJack::Deck).to receive(:new).and_return(deck)
        allow(BlackJack::ResultCalculator).to receive(:call).and_call_original

        console.queue_select(:open_cards)
        console.queue_yes(false)
        runner.start

        expect(console.output).to include('Счет игрока:  16')
        expect(console.output).to include('Счет диллера: 21')
        expect(console.output).to include('Диллер выиграл!')
        expect(user.account).to eq(90) # 100 - ставка 10
      end
    end

    context 'обоюдный перебор' do
      it 'возвращает ставки и не переносит банк в следующий раунд' do
        allow(BlackJack::ResultCalculator).to receive(:call).and_return(:double_bust)
        console.queue_select(:open_cards)
        console.queue_yes(false)

        runner.start

        # 100 - ставка 10 + возврат ставки 10
        expect(user.account).to eq(100)
        expect(comp.account).to eq(100)
        expect(console.output).to include('Победителя нет!')
      end
    end

    context 'ставка, не делящая стартовый счёт нацело' do
      let(:settings) { BlackJack::Settings.new(opening_account: 100, bet_per_step: 30) }

      it 'завершается с сообщением, а не уходит в минус' do
        # 100 / 30: счета 70 -> 40 -> 10 -> ставка ограничивается десяткой -> 0 -> конец игры.
        console.queue_select(:open_cards, :open_cards, :open_cards, :open_cards)
        console.queue_yes(true, true, true)
        allow(BlackJack::ResultCalculator).to receive(:call).and_return(:comp)

        runner.start

        expect(user.account).to eq(0)
        expect(console.output).to include('У вас закончились деньги. Вы не можете больше играть!')
      end
    end

    context 'паузы между ходами' do
      it 'ставит паузу перед повторным запросом действия' do
        # Детерминированная колода: игрок K+9 (19), дилер 10+7 (17).
        cards = %w[K 9 10 7 5 5 5].map { |rank| BlackJack::Card.new(suit: '♠', rank: rank) }
        allow(BlackJack::Deck).to receive(:new).and_return(BlackJack::Deck.new(cards))

        console.queue_select(:take_card, :open_cards)
        console.queue_yes(false)
        runner.start

        expect(console.sleep_requests).to eq([BlackJack::Runner::PAUSE_BETWEEN_MOVES])
      end
    end
  end
end
