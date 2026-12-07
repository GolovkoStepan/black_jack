# frozen_string_literal: true

module BlackJack
  # Настройки игры: стартовый счёт и размер ставки.
  # Создаётся в точке входа (exe/black_jack) и передаётся вниз через конструкторы.
  Settings = Data.define(:opening_account, :bet_per_step) do
    # Прочитать настройки из окружения. Дефолты: 100 / 10.
    def self.from_env(env = ENV)
      new(
        opening_account: Integer(env.fetch('OPENING_ACCOUNT', '100')),
        bet_per_step: Integer(env.fetch('BET_PER_STEP', '10'))
      )
    end
  end
end
