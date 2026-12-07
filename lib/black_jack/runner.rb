# frozen_string_literal: true

module BlackJack
  # Цикл игры: раунды, проверка банкротства, вопрос «продолжить?».
  class Runner
    # Пауза между ходами (секунд).
    PAUSE_BETWEEN_MOVES = 2.5

    def initialize(settings:, console:, user: nil, comp: nil)
      @settings = settings
      @console = console
      @user = user || User.new(settings.opening_account)
      @comp = comp || Computer.new(settings.opening_account)
      @betting = Betting.new(bet_per_step: settings.bet_per_step)
      @renderer = Interface.new(console: console)
    end

    attr_reader :user, :comp, :betting, :renderer

    def start
      loop do
        @console.clear
        play_round

        break if bankrupt?
        break unless @console.yes?('Вы хотите продолжить?')
      end
    end

    private

    def play_round
      # Новая колода каждый раунд — легальное правило, состояние не переносится.
      deck = Deck.new
      @first_move = true

      @betting.place(user, comp)
      renderer.render_bets_info(comp, user, @betting.pot)

      round = Round.new(user: user, comp: comp, deck: deck, renderer: renderer)
      round.deal
      renderer.render_game_board(comp, user)

      round.play { next_action }

      settle_round
    end

    # Пауза после первого хода, очистка экрана, показ стола и запрос действия игрока.
    def next_action
      unless @first_move
        @console.sleep(PAUSE_BETWEEN_MOVES)
        @console.clear
        renderer.render_all(comp, user, @betting.pot)
      end
      @first_move = false

      renderer.render_actions_menu(user)
    end

    def settle_round
      winner = ResultCalculator.call(user.current_score, comp.current_score)
      @betting.settle(winner, user, comp)
      renderer.render_round_result(comp, user, @betting.pot, { winner: winner })
    end

    # Игра окончена, если у кого-то кончились деньги.
    def bankrupt?
      if user.account.zero?
        renderer.print_msg 'У вас закончились деньги. Вы не можете больше играть!'
        return true
      end

      if comp.account.zero?
        renderer.print_msg 'У диллера закончились деньги. Он не может больше играть!'
        return true
      end

      false
    end
  end
end
