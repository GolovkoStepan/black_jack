# frozen_string_literal: true

RSpec.describe BlackJack::Console do
  let(:console) { described_class.new }
  let(:prompt) { instance_double(TTY::Prompt) }

  before do
    allow(TTY::Prompt).to receive(:new).and_return(prompt)
  end

  describe '#puts' do
    it 'печатает строку в stdout' do
      expect { console.puts('hello') }.to output("hello\n").to_stdout
    end
  end

  describe '#select' do
    it 'спрашивает выбор через prompt и возвращает ответ' do
      allow(prompt).to receive(:select).with('Вопрос?', %i[a b]).and_return(:b)
      expect(console.select('Вопрос?', %i[a b])).to eq(:b)
    end
  end

  describe '#yes?' do
    it 'задает вопрос через prompt и возвращает ответ' do
      allow(prompt).to receive(:yes?).with('Продолжить?').and_return(true)
      expect(console.yes?('Продолжить?')).to be true
    end
  end

  describe '#keypress' do
    it 'ожидает нажатие клавиши через prompt' do
      expect(prompt).to receive(:keypress).with('Нажмите клавишу')
      console.keypress('Нажмите клавишу')
    end
  end

  describe '#clear' do
    it 'очищает экран' do
      allow(console).to receive(:system).with('clear').and_return(true)
      console.clear
      expect(console).to have_received(:system).with('clear')
    end
  end

  describe '#sleep' do
    it 'делает паузу заданное количество секунд' do
      allow(Kernel).to receive(:sleep)
      console.sleep(2.5)
      expect(Kernel).to have_received(:sleep).with(2.5)
    end
  end

  describe '#prompt' do
    it 'мемоизирует экземпляр prompt' do
      allow(prompt).to receive(:select)
      console.select('q1', [])
      console.select('q2', [])
      expect(TTY::Prompt).to have_received(:new).once
    end
  end
end
