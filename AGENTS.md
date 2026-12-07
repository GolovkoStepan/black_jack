# BlackJack — Agent Guide

## Что это

Ruby-гем, реализующий игру «Блек Джек» (Blackjack) с компьютерным дилером. CLI-приложение на `tty-prompt`. Версия: 0.0.1.

## Сборка, тесты, линтинг

```shell
bundle install          # зависимости
rake spec               # или `bundle exec rspec` — 205 примеров + отчёт SimpleCov в coverage/
rubocop                 # линтинг (см. gotcha ниже)
rake build              # собрать .gem в pkg/
rake install            # установить гем локально
rake release            # тег + push на rubygems.org
```

CI: `.github/workflows/ci.yml` — rubocop + rspec, Ruby 4.0.7.

## Структура (неочевидное)

| Путь | Содержимое |
|---|---|
| `lib/black_jack.rb` | Точка загрузки; `require` всех классов; пустой модуль `BlackJack` |
| `exe/black_jack` | Бинарник: `Settings.from_env` → `Runner.new(settings:, console:).start` |
| `lib/black_jack/runner.rb` | Цикл игры: раунды, банкротство, «продолжить?». Паузы/очистка экрана — через `Console` |
| `lib/black_jack/round.rb` | Один раунд: раздача, ходы, лимит 3 карт. Колода — через конструктор. После открытия игрока дилер доигрывает руку до 17 (или лимита 3 карт). Неизвестное действие → `ArgumentError` |
| `lib/black_jack/betting.rb` | Ставки и пот. Каждый ставит фиксированную сумму, ограниченную его счётом; при ничьей и обоюдном переборе фактические ставки возвращаются (`return_stakes`) |
| `lib/black_jack/result_calculator.rb` | Чистая функция «счёт игрока / счёт дилера → исход» (`:user`/`:comp`/`:dead_heat`/`:double_bust`) |
| `lib/black_jack/settings.rb` | `Data.define(:opening_account, :bet_per_step)` + `from_env` (дефолты 100/10). Единственный механизм конфигурирования |
| `lib/black_jack/console.rb` | Тонкая обёртка над терминалом (`puts`/`select`/`yes?`/`keypress`/`clear`/`sleep`). Весь IO приложения — только через неё |
| `lib/black_jack/interface.rb` | Класс рендеринга CLI. `Console` передаётся через конструктор. **Не создавать `TTY::Prompt` в обход `Console`** |
| `lib/black_jack/deck.rb` | Колода: владеет состоянием, `draw` перетасовывает при исчерпании. Новая колода каждый раунд — легальное правило |
| `lib/black_jack/hand.rb` | Модель руки: `score` (туз 11/1), `busted?` через `Card#value`. Мягкость руки — приватный предикат `soft_hand?` внутри `score` |
| `lib/black_jack/common/player.rb` | Миксин `Common::Player` — переиспользуется в `User` и `Computer`. Карты раздаёт `Round` (`add_cards`), о колоде игрок не знает |
| `spec/lib/black_jack/` | Тесты по структуре lib. Для IO используется `FakeConsole` (`spec/support/fake_console.rb`) |

## Документация

Подробная техническая документация — в `docs/`:

- [docs/architecture.md](docs/architecture.md) — классы, ответственности, поток раунда, проектные решения
- [docs/game-rules.md](docs/game-rules.md) — правила игры, стоимость карт, итоги раундов
- [docs/configuration.md](docs/configuration.md) — переменные окружения `OPENING_ACCOUNT` / `BET_PER_STEP`
- [docs/development.md](docs/development.md) — тесты, покрытие, линтинг, конвенции, подводные камни

## Конвенции

- **Язык комментариев и документации** — русский. README, PLAN.md, комментарии в коде, строки интерфейса — всё на русском.
- `# frozen_string_literal: true` в каждом файле.
- RSpec: формат `documentation`, `--color`, `spec_helper` автоматически.
- Rubocop: отключены `Style/Documentation`, все метрики (`ClassLength`, `MethodLength`, `BlockLength`, `AbcSize`, `Complexity`). Не включайте их обратно без обсуждения.
- Правила игры описаны в README: дилер стоит на 17 и более (включая мягкий 17), при ничьей и обоюдном переборе ставки возвращаются, pot не переносится между раундами, дилер доигрывает руку после открытия игрока.

## Gotchas

1. **Rubocop и `base64`:** `base64` удалена из default gems, поэтому она явно добавлена в dev-зависимости гема (`black_jack.gemspec`). Не удалять её.
2. **Конфигурация — только через `Settings`:** классы не читают `ENV`/`ARGV` сами; настройки создаются в `exe/black_jack` и передаются через конструкторы.
3. **IO — только через `Console`:** `sleep`/`system 'clear'`/`TTY::Prompt` не вызывать из бизнес-логики (`Round`, `Runner`, `Betting` и т.д.).
4. **`Round#play` падает на неизвестном действии** (`ArgumentError`) — это защита от бесконечного цикла; в спеках действия подаются через очередь.
