# frozen_string_literal: true

RSpec.describe BlackJack::Round do
  let(:console) { FakeConsole.new }
  let(:renderer) { BlackJack::Interface.new(console: console) }
  let(:user) { BlackJack::User.new(100) }
  let(:comp) { BlackJack::Computer.new(100) }

  # Колода с заданным порядком карт: раздача идет с начала списка.
  def deck_with(*ranks)
    cards = ranks.map { |rank| BlackJack::Card.new(suit: '♠', rank: rank) }
    BlackJack::Deck.new(cards)
  end

  # Раздать карты из ranks и сыграть раунд, подавая игроку действия из choices.
  def play_round(ranks, *choices)
    round = described_class.new(user: user, comp: comp, deck: deck_with(*ranks), renderer: renderer)
    round.deal
    queue = choices.dup
    round.play { queue.shift }
    round
  end

  describe '#deal' do
    subject(:round) do
      described_class.new(user: user, comp: comp, deck: deck_with(*%w[K 9 5 6]), renderer: renderer)
    end

    it 'раздает игроку две карты' do
      round.deal
      expect(user.cards.count).to eq(2)
    end

    it 'раздает дилеру две карты' do
      round.deal
      expect(comp.cards.count).to eq(2)
    end

    it 'очищает карты игроков перед раздачей' do
      user.add_cards(BlackJack::Deck.new.draw(5))
      comp.add_cards(BlackJack::Deck.new.draw(5))

      round.deal

      expect(user.cards.count).to eq(2)
      expect(comp.cards.count).to eq(2)
    end
  end

  describe '#play' do
    context 'когда игрок пропускает ход' do
      it 'не добавляет карт и выводит сообщение' do
        play_round(%w[K 9 5 6], :skipping, :open_cards)
        expect(user.cards.count).to eq(2)
        expect(console.output).to include('Ход игрока: Вы пропускаете ход')
      end
    end

    context 'когда игрок берет карту' do
      it 'добавляет карту игроку' do
        play_round(%w[K 9 5 6 10], :take_card, :open_cards)
        expect(user.cards.count).to eq(3)
      end

      it 'выводит сообщение' do
        play_round(%w[K 9 5 6 10], :take_card, :open_cards)
        expect(console.output).to include('Ход игрока: Вы берете карту')
      end
    end

    context 'когда у игрока уже 3 карты' do
      it 'превращает добавление карты в пропуск хода' do
        # Игрок K+9 (19), дилер 10+7 (17). Игрок берет 8, затем пытается взять четвертую.
        play_round(%w[K 9 10 7 8 6], :take_card, :take_card, :open_cards)
        expect(user.cards.count).to eq(3)
        expect(console.output).to include('Ход игрока: Вы пропускаете ход')
      end
    end

    context 'когда игрок открывает карты' do
      it 'завершает раунд после того, как дилер доиграл руку' do
        # Игрок K+9 (19) открывает; дилер 5+6 = 11 добирает 10 -> 21.
        play_round(%w[K 9 5 6 10], :open_cards)
        expect(comp.current_score).to eq(21)
        expect(comp.cards.count).to eq(3)
        expect(console.output).to include('Ход игрока: Все открывают карты')
        expect(console.output).to include('Ход диллера: Диллер берет карту')
      end

      # Регрессия: игрок открывает на 16, дилер на 11 — дилер обязан добрать.
      it 'дилер добирает после открытия игрока на меньшую сумму' do
        play_round(%w[K 6 5 6 10], :open_cards)
        expect(user.current_score).to eq(16)
        expect(comp.current_score).to eq(21) # 5 + 6 + 10
      end
    end

    context 'когда у обоих по 3 карты' do
      it 'завершает раунд без открытия карт' do
        # Игрок берет 10 (стало 3), дилер при 11 берет 8 (стало 3) — раунд завершен.
        play_round(%w[K 9 5 6 10 8], :take_card)

        expect(user.cards.count).to eq(3)
        expect(comp.cards.count).to eq(3)
        expect(console.output).not_to include('Все открывают карты')
      end
    end

    context 'при неизвестном действии игрока' do
      it 'падает с ArgumentError, а не зацикливается' do
        expect { play_round(%w[K 9 5 6], :wrong_action) }
          .to raise_error(ArgumentError, /неизвестное действие игрока/)
      end
    end

    context 'поведение дилера' do
      it 'добирает карту при сумме меньше 17' do
        # Дилер 5+6 = 11, добрал 10 -> 21.
        play_round(%w[K 9 5 6 10], :skipping, :open_cards)
        expect(comp.cards.count).to eq(3)
        expect(console.output).to include('Ход диллера: Диллер берет карту')
      end

      it 'стоит при сумме 17 и больше' do
        # Дилер 10+7 = 17 — стоит.
        play_round(%w[K 9 10 7 5], :skipping, :open_cards)
        expect(comp.cards.count).to eq(2)
        expect(console.output).to include('Ход диллера: Диллер пропускает ход')
      end

      it 'стоит на туз + 6 (17): дилер стоит и на мягком 17' do
        play_round(%w[K 9 A 6 5], :skipping, :open_cards)
        expect(comp.current_score).to eq(17)
        expect(comp.cards.count).to eq(2)
      end

      it 'превращает добор при 3 картах в пропуск хода' do
        # Дилер получает A+2 = 12, добирает 3 (A+2+3 = 16, уже 3 карты),
        # но добирать больше не может — следующий ход только пропуск.
        play_round(%w[K 9 A 2 3], :skipping, :skipping, :open_cards)
        expect(comp.cards.count).to eq(3)
        expect(console.output).to include('Ход диллера: Диллер пропускает ход')
      end
    end
  end
end
