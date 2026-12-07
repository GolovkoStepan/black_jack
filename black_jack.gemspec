# frozen_string_literal: true

require_relative 'lib/black_jack/version'

Gem::Specification.new do |spec|
  spec.name          = 'black_jack'
  spec.version       = BlackJack::VERSION
  spec.authors       = ['s.golovko']
  spec.email         = ['stepagolovko1993@gmail.com']

  spec.summary       = 'Game Black Jack'
  spec.description   = 'Program for playing blackjack against computer'

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    `git ls-files -z`.split("\x0").reject do |f|
      # тесты и документация репозитория не нужны в рантайме
      f.match(%r{^(test|spec|features|docs)/})
    end
  end

  spec.bindir        = 'exe'
  spec.executables   = spec.files.grep(%r{^exe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  spec.required_ruby_version = '>= 3.4'

  spec.add_development_dependency 'base64'
  spec.add_development_dependency 'rake', '~> 13.0'
  spec.add_development_dependency 'rspec', '~> 3.13'
  spec.add_development_dependency 'rubocop', '~> 1.70'
  spec.add_development_dependency 'simplecov', '~> 1.3'
  spec.add_development_dependency 'tty-prompt', '~> 0.23.1'
  spec.metadata['rubygems_mfa_required'] = 'true'
end
