# frozen_string_literal: true

module BlackJack
  # Один раунд: раздача, ходы, лимит в 3 карты.
  # Карты раздаёт колода, переданная через конструктор; игрок не знает о колоде.
  class Round
    def initialize(user:, comp:, deck:, renderer:)
      @user = user
      @comp = comp
      @deck = deck
      @renderer = renderer
      @ended = false
    end

    # Раздать по две карты каждому, очистив предыдущие.
    def deal
      @user.remove_cards
      @user.add_cards(@deck.draw(2))

      @comp.remove_cards
      @comp.add_cards(@deck.draw(2))
    end

    # Сыграть раунд: пока игрок не откроет карты и пока у обоих есть меньше 3 карт.
    # choice_provider — блок, возвращающий действие игрока (:skipping, :take_card, :open_cards).
    # После открытия карт игрок останавливается, но дилер доигрывает руку до 17
    # (или пока не наберёт 3 карты) — исход считается по его финальной руке.
    def play(&choice_provider)
      loop do
        break if finished?

        apply_user_move(choice_provider.call)

        if @ended
          complete_comp_hand
          break
        end

        apply_comp_move
      end

      self
    end

    private

    def finished?
      @ended || (@user.three_cards_taken? && @comp.three_cards_taken?)
    end

    def apply_user_move(move)
      case move
      when :skipping
        @renderer.user_move_msg('Вы пропускаете ход')
      when :take_card
        take_user_card
      when :open_cards
        @ended = true
        @renderer.user_move_msg('Все открывают карты')
      else
        raise ArgumentError, "неизвестное действие игрока: #{move.inspect}"
      end
    end

    def take_user_card
      if @user.three_cards_taken?
        @renderer.user_move_msg('Вы пропускаете ход')
      else
        @user.add_cards(@deck.draw(1))
        @renderer.user_move_msg('Вы берете карту')
      end
    end

    def apply_comp_move
      case @comp.choose_action
      when :skipping
        @renderer.comp_move_msg('Диллер пропускает ход')
      when :take_card
        take_comp_card
      end
    end

    def take_comp_card
      if @comp.three_cards_taken?
        @renderer.comp_move_msg('Диллер пропускает ход')
      else
        @comp.add_cards(@deck.draw(1))
        @renderer.comp_move_msg('Диллер берет карту')
      end
    end

    # Дилер доигрывает руку после открытия игрока:
    # добирает карты, пока сумма меньше 17 и не выбран лимит в 3 карты.
    def complete_comp_hand
      while @comp.choose_action == :take_card && !@comp.three_cards_taken?
        @comp.add_cards(@deck.draw(1))
        @renderer.comp_move_msg('Диллер берет карту')
      end
    end
  end
end
