# frozen_string_literal: true

RSpec.describe BlackJack::Interface do
  let(:console) { FakeConsole.new }
  let(:subject) { described_class.new(console: console) }

  let(:user) { BlackJack::User.new(100) }
  let(:comp) { BlackJack::Computer.new(100) }
  let(:bank) { 20 }

  describe '#console' do
    it 'хранит переданную консоль' do
      expect(subject.console).to eq(console)
    end
  end

  describe '#render_game_board' do
    before do
      comp.add_cards(BlackJack::Deck.new.draw(2))
      user.add_cards(BlackJack::Deck.new.draw(2))
    end

    it 'выводит заголовок карт дилера' do
      subject.render_game_board(comp, user)
      expect(console.output).to include('=== Карты диллера:')
    end

    it 'выводит заголовок карт игрока' do
      subject.render_game_board(comp, user)
      expect(console.output).to include('=== Ваши карты:')
    end

    it 'выводит счет игрока' do
      subject.render_game_board(comp, user)
      expect(console.output).to include("=== Ваш счет: #{user.current_score}")
    end

    it 'рендерит закрытые карты дилера' do
      subject.render_game_board(comp, user)
      expect(console.output).to include('░')
    end

    it 'рендерит открытые карты игрока' do
      subject.render_game_board(comp, user)
      expect(console.output).to include('┌')
      expect(console.output).to include('└')
    end
  end

  describe '#render_bets_info' do
    it 'выводит остаток игрока' do
      subject.render_bets_info(comp, user, bank)
      expect(console.output).to include("=== Ваш остаток: $#{user.account}")
    end

    it 'выводит остаток дилера' do
      subject.render_bets_info(comp, user, bank)
      expect(console.output).to include("=== Остаток диллера: $#{comp.account}")
    end

    it 'выводит размер банка' do
      subject.render_bets_info(comp, user, bank)
      expect(console.output).to include("=== Банк: $#{bank}")
    end
  end

  describe '#render_all' do
    before do
      comp.add_cards(BlackJack::Deck.new.draw(2))
      user.add_cards(BlackJack::Deck.new.draw(2))
    end

    it 'рендерит и ставки, и игровое поле' do
      subject.render_all(comp, user, bank)
      expect(console.output).to include('=== Ваш остаток:')
      expect(console.output).to include('=== Карты диллера:')
    end
  end

  describe '#render_actions_menu' do
    context 'когда у игрока меньше 3 карт' do
      it 'предлагает все три действия' do
        subject.render_actions_menu(user)

        choices = console.select_requests.first[:choices]
        expect(choices.map { |choice| choice[:value] })
          .to eq(%i[skipping take_card open_cards])
        expect(choices.last).not_to have_key(:disabled)
      end

      it 'возвращает ответ консоли' do
        console.queue_select(:take_card)
        expect(subject.render_actions_menu(user)).to eq(:take_card)
      end

      it 'задает вопрос «Выберите действие»' do
        subject.render_actions_menu(user)
        expect(console.select_requests.first[:question]).to eq('Выберите действие')
      end
    end

    context 'когда у игрока 3 карты' do
      it 'отключает действие «Добавить карту»' do
        user.add_cards(BlackJack::Deck.new.draw(3))
        subject.render_actions_menu(user)

        choices = console.select_requests.first[:choices]
        expect(choices).to include(hash_including(name: 'Добавить карту', disabled: '(у вас уже 3 карты)'))
      end
    end
  end

  describe '#render_all_cards' do
    before do
      comp.add_cards(BlackJack::Deck.new.draw(2))
      user.add_cards(BlackJack::Deck.new.draw(2))
    end

    it 'рендерит открытые карты (не закрытые)' do
      subject.render_all_cards(comp, user, bank)
      expect(console.output).not_to include('░')
    end

    it 'показывает карты дилера с форматом' do
      subject.render_all_cards(comp, user, bank)
      expect(console.output).to include('=== Карты диллера:')
    end

    it 'показывает карты игрока с форматом' do
      subject.render_all_cards(comp, user, bank)
      expect(console.output).to include('=== Ваши карты:')
    end

    it 'показывает счет игрока' do
      subject.render_all_cards(comp, user, bank)
      expect(console.output).to include("=== Ваш счет: #{user.current_score}")
    end
  end

  describe '#render_round_result' do
    before do
      comp.add_cards(BlackJack::Deck.new.draw(2))
      user.add_cards(BlackJack::Deck.new.draw(2))
    end

    context 'когда выиграл игрок' do
      it 'выводит сообщение о победе игрока' do
        subject.render_round_result(comp, user, bank, { winner: :user })
        expect(console.output).to include('Игрок выиграл!')
      end
    end

    context 'когда выиграл дилер' do
      it 'выводит сообщение о победе дилера' do
        subject.render_round_result(comp, user, bank, { winner: :comp })
        expect(console.output).to include('Диллер выиграл!')
      end
    end

    context 'когда ничья' do
      it 'выводит сообщение о ничьей' do
        subject.render_round_result(comp, user, bank, { winner: :dead_heat })
        expect(console.output).to include('Ничья!')
      end
    end

    context 'когда победителя нет' do
      it 'выводит сообщение об отсутствии победителя' do
        subject.render_round_result(comp, user, bank, { winner: nil })
        expect(console.output).to include('Победителя нет!')
      end
    end

    it 'показывает оба счета' do
      subject.render_round_result(comp, user, bank, { winner: :user })
      expect(console.output).to include("Счет игрока:  #{user.current_score}")
      expect(console.output).to include("Счет диллера: #{comp.current_score}")
    end

    it 'очищает экран' do
      subject.render_round_result(comp, user, bank, { winner: :user })
      expect(console.clear_count).to eq(1)
    end
  end

  describe '#user_move_msg' do
    it 'выводит сообщение с префиксом игрока' do
      subject.user_move_msg('Тестовое сообщение')
      expect(console.output).to eq("Ход игрока: Тестовое сообщение\n")
    end
  end

  describe '#comp_move_msg' do
    it 'выводит сообщение с префиксом дилера' do
      subject.comp_move_msg('Тестовое сообщение')
      expect(console.output).to eq("Ход диллера: Тестовое сообщение\n")
    end
  end

  describe '#inline_cards_render' do
    it 'рендерит карты бок о бок' do
      card1 = BlackJack::Card.new(suit: '♠', rank: 'A')
      card2 = BlackJack::Card.new(suit: '♥', rank: 'K')
      cards = [card1.format_card, card2.format_card]
      result = subject.inline_cards_render(cards)
      expect(result).to include('A')
      expect(result).to include('K')
      expect(result).to include('♠')
      expect(result).to include('♥')
    end

    it 'обрабатывает одну карту' do
      card = BlackJack::Card.new(suit: '♣', rank: '5')
      result = subject.inline_cards_render([card.format_card])
      expect(result).to include('5')
      expect(result).to include('♣')
    end

    it 'обрабатывает несколько карт' do
      card1 = BlackJack::Card.new(suit: '♠', rank: 'A')
      card2 = BlackJack::Card.new(suit: '♥', rank: 'K')
      card3 = BlackJack::Card.new(suit: '♦', rank: 'Q')
      cards = [card1.format_card, card2.format_card, card3.format_card]
      result = subject.inline_cards_render(cards)
      expect(result).to include('A')
      expect(result).to include('K')
      expect(result).to include('Q')
    end
  end

  describe '#print_msg' do
    it 'выводит переданное сообщение' do
      subject.print_msg('Hello')
      expect(console.output).to eq("Hello\n")
    end
  end
end
