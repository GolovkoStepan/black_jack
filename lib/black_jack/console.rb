# frozen_string_literal: true

require 'tty-prompt'

module BlackJack
  # Тонкая обёртка над вводом-выводом терминала.
  # Весь ввод-вывод приложения идёт через этот класс, чтобы бизнес-логика
  # не зависела от терминала и легко тестировалась.
  class Console
    def puts(*)
      $stdout.puts(*)
    end

    def select(question, choices)
      prompt.select(question, choices)
    end

    def yes?(question)
      prompt.yes?(question)
    end

    def keypress(message)
      prompt.keypress(message)
    end

    def clear
      system 'clear'
    end

    def sleep(seconds)
      Kernel.sleep(seconds)
    end

    private

    def prompt
      @prompt ||= TTY::Prompt.new
    end
  end
end
