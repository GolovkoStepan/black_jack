# frozen_string_literal: true

module BlackJack
  # Настройки игры: стартовый счёт и размер ставки.
  # Создаётся в точке входа (exe/black_jack) и передаётся вниз через конструкторы.
  Settings = Data.define(:opening_account, :bet_per_step) do
    # Прочитать настройки из окружения. Дефолты: 100 / 10.
    # Значения должны быть положительными целыми: опечатка в ENV не должна
    # молча ломать игру (отрицательный счёт/ставка, ноль или не-число).
    # Невалидное значение -> ArgumentError.
    def self.from_env(env = ENV)
      new(
        opening_account: positive_integer(env.fetch('OPENING_ACCOUNT', '100'), 'OPENING_ACCOUNT'),
        bet_per_step: positive_integer(env.fetch('BET_PER_STEP', '10'), 'BET_PER_STEP')
      )
    end

    def self.positive_integer(value, name)
      number = Integer(value, exception: false)
      raise ArgumentError, "#{name}: ожидается целое число, получено #{value.inspect}" unless number

      raise ArgumentError, "#{name}: ожидается положительное целое, получено #{value.inspect}" unless number.positive?

      number
    end
  end
end
