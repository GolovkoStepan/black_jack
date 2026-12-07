# frozen_string_literal: true

module BlackJack
  # Настройки игры: стартовый счёт и размер ставки.
  # Создаётся в точке входа (exe/black_jack) и передаётся вниз через конструкторы.
  Settings = Data.define(:opening_account, :bet_per_step)

  # TODO(§4): заменить на Settings.from_env с чтением ENV.
  Settings::OPENING_ACCOUNT = 100
  Settings::BET_PER_STEP    = 10
end
