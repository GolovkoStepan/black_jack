# frozen_string_literal: true

module BlackJack
  # Рендеринг игрового состояния в консоль.
  # Весь ввод-вывод идёт через Console, переданный в конструкторе.
  class Interface
    def initialize(console:)
      @console = console
    end

    attr_reader :console

    def render_game_board(comp, user)
      console.puts '=== Карты диллера:'
      console.puts inline_cards_render(comp.cards.map(&:hidden_card))

      console.puts '=== Ваши карты:'
      console.puts inline_cards_render(user.cards.map(&:format_card))

      console.puts "=== Ваш счет: #{user.current_score}"
    end

    def render_bets_info(comp, user, bank)
      console.puts "=== Ваш остаток: $#{user.account}"
      console.puts "=== Остаток диллера: $#{comp.account}"
      console.puts "=== Банк: $#{bank}"
      console.puts ''
    end

    def render_all(comp, user, bank)
      render_bets_info(comp, user, bank)
      render_game_board(comp, user)
    end

    def render_actions_menu(user)
      choices = [
        { name: 'Пропустить ход', value: :skipping },
        { name: 'Добавить карту', value: :take_card },
        { name: 'Открыть карты', value: :open_cards }
      ]

      choices[1].merge!({ disabled: '(у вас уже 3 карты)' }) if user.cards.count == 3

      console.select('Выберите действие', choices)
    end

    def render_all_cards(comp, user, bank)
      render_bets_info(comp, user, bank)

      console.puts '=== Карты диллера:'
      console.puts inline_cards_render(comp.cards.map(&:format_card))

      console.puts '=== Ваши карты:'
      console.puts inline_cards_render(user.cards.map(&:format_card))

      console.puts "=== Ваш счет: #{user.current_score}"
    end

    def render_round_result(comp, user, bank, options)
      console.clear
      render_all_cards(comp, user, bank)

      console.puts ''
      console.puts "Счет игрока:  #{user.current_score}"
      console.puts "Счет диллера: #{comp.current_score}"

      case options[:winner]
      when :comp
        console.puts 'Диллер выиграл!'
      when :user
        console.puts 'Игрок выиграл!'
      when :dead_heat
        console.puts 'Ничья!'
      else
        console.puts 'Победителя нет!'
      end

      console.puts ''
    end

    def user_move_msg(msg)
      console.puts "Ход игрока: #{msg}"
    end

    def comp_move_msg(msg)
      console.puts "Ход диллера: #{msg}"
    end

    def inline_cards_render(cards)
      first, *rest = cards.map { |card| card.split("\n") }
      first.zip(*rest).map(&:join).join("\n")
    end

    def print_msg(msg)
      console.puts msg
    end
  end
end
