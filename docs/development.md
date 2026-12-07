# Разработка

## Команды

```shell
bundle install          # зависимости
rake spec               # тесты + SimpleCov-отчёт в coverage/
bundle exec rspec       # то же самое, прямой запуск RSpec (покрытие пишется в обоих случаях)
rubocop                 # линтинг
rake build              # собрать .gem в pkg/
rake install            # установить гем локально
rake release            # тег + push на rubygems.org
```

CI: `.github/workflows/ci.yml` — rubocop + rspec, Ruby 4.0.7.

В собираемый гем не попадают `spec/`, `test/`, `features/` и `docs/`
(см. исключение в `black_jack.gemspec`) — документация нужна в репозитории,
а не в рантайме.

## Тесты

- Формат RSpec — `documentation`, `--color`; `spec_helper` подключается автоматически.
- Текущее состояние: **205 примеров, 100% покрытие по строкам** (SimpleCov, `coverage/index.html`).
- Спеки лежат по структуре `lib` (`spec/lib/black_jack/...`).

### Конвенции тестирования

- **IO — только через фейк.** Для тестов есть `FakeConsole`
  (`spec/support/fake_console.rb`): пишет вывод в строку, ответы на
  `select`/`yes?` задаются заранее (`queue_select`, `queue_yes`),
  `clear`/`sleep` считаются, а не выполняются. Подменять `sleep`/`system`
  моками не нужно.
- **Колоды в тестах — детерминированные.** `Deck.new([...])` сохраняет порядок
  карт, раздача идёт с начала списка — это позволяет задавать точные расклады
  (см. `round_spec`).
- **Исходы раундов в `runner_spec` стабятся** через
  `allow(BlackJack::ResultCalculator).to receive(:call)`, чтобы счета после
  раунда были детерминированными; когда нужен настоящий исход —
  `and_call_original`.
- **Тесты на приватные методы через `instance_variable_get` запрещены** —
  только публичное поведение.
- Действия игрока в `Round#play` подаются очередью (`queue.shift`);
  неизвестное действие вызывает `ArgumentError` — это защита от бесконечного
  цикла, а не баг.

## Линтинг

RuboCop настроен в `.rubocop.yml`. Отключены (по согласованию с проектом —
не включать обратно без обсуждения):

- `Style/Documentation`;
- все метрики: `ClassLength`, `MethodLength`, `BlockLength`, `AbcSize`,
  `PerceivedComplexity`, `CyclomaticComplexity`;
- несколько точечных коп (`Gemspec/DevelopmentDependencies`,
  `Lint/UselessAssignment`, `Lint/MissingSuper`, `Layout/LineLength` и др.).

## Подводные камни

1. **`base64` в dev-зависимостях гема** (`black_jack.gemspec`) — не удалять:
   удалена из default gems, RuboCop без неё падает.
2. **Конфигурация — только через `Settings`.** Не читать `ENV`/`ARGV` внутри
   бизнес-классов.
3. **IO — только через `Console`.** Не вызывать `sleep`, `system`, `TTY::Prompt`
   из `Round`, `Runner`, `Betting` и т.д.
4. **Язык кода и документации — русский** (комментарии, строки интерфейса,
   спеки). Исключение — имена методов/переменных и общепринятые термины.
5. `# frozen_string_literal: true` — в каждом файле.

## Изменение правил игры

Правила зафиксированы в [game-rules.md](game-rules.md) и краткой секции README.
При изменении правил обновлять одновременно: код (`Round`/`Betting`/
`ResultCalculator`/`Computer`), спеки, README и `docs/`.

## Связанные документы

- [Архитектура](architecture.md) — классы и проектные решения.
- [Правила игры](game-rules.md).
- [Конфигурация](configuration.md).
