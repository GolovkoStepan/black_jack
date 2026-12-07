# frozen_string_literal: true

# Фейк консоли для тестов: пишет вывод в строку,
# ответы на select/yes? задаются заранее через queue_select/queue_yes.
class FakeConsole < BlackJack::Console
  attr_reader :output, :select_requests, :yes_requests, :clear_count, :sleep_requests

  def initialize
    @output = +''
    @select_requests = []
    @select_responses = []
    @yes_requests = []
    @yes_responses = []
    @clear_count = 0
    @sleep_requests = []
  end

  def puts(*args)
    @output << args.join(' ') << "\n"
  end

  def select(question, choices)
    @select_requests << { question: question, choices: choices }
    @select_responses.shift
  end

  def yes?(question)
    @yes_requests << question
    @yes_responses.shift
  end

  def keypress(_message)
    nil
  end

  def clear
    @clear_count += 1
  end

  def sleep(seconds)
    @sleep_requests << seconds
  end

  # Заготовить ответы для select (по одному на каждый вызов).
  def queue_select(*responses)
    @select_responses.concat(responses)
    self
  end

  # Заготовить ответы для yes?.
  def queue_yes(*responses)
    @yes_responses.concat(responses)
    self
  end

  def output_lines
    output.lines.map(&:chomp)
  end
end
