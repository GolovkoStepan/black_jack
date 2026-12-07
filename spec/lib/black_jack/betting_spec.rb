# frozen_string_literal: true

RSpec.describe BlackJack::Betting do
  subject(:betting) { described_class.new(bet_per_step: 10) }

  let(:user) { BlackJack::User.new(100) }
  let(:comp) { BlackJack::Computer.new(100) }

  describe '#pot' do
    it 'в начале игры пуст' do
      expect(betting.pot).to eq(0)
    end
  end

  describe '#place' do
    it 'вычитает ставку из счета игрока' do
      expect { betting.place(user, comp) }.to change { user.account }.by(-10)
    end

    it 'вычитает ставку из счета дилера' do
      expect { betting.place(user, comp) }.to change { comp.account }.by(-10)
    end

    it 'увеличивает пот на сумму ставок' do
      expect { betting.place(user, comp) }.to change { betting.pot }.by(20)
    end

    it 'накапливает пот при повторных вызовах' do
      betting.place(user, comp)
      betting.place(user, comp)
      expect(betting.pot).to eq(40)
    end

    context 'когда у игрока не хватает денег на полную ставку' do
      let(:user) { BlackJack::User.new(5) }

      it 'берёт только сколько есть на счёте' do
        betting.place(user, comp)
        expect(user.account).to eq(0)
      end

      it 'не даёт счёту уйти в минус' do
        betting.place(user, comp)
        expect(user.account).to be >= 0
      end

      it 'увеличивает пот на сумму фактических ставок' do
        betting.place(user, comp)
        # игрок ставит 5, дилер — 10
        expect(betting.pot).to eq(15)
      end
    end

    context 'при разных счетах' do
      let(:user) { BlackJack::User.new(5) }
      let(:comp) { BlackJack::Computer.new(100) }

      it 'каждый ставит фактически сколько может' do
        betting.place(user, comp)
        expect(user.account).to eq(0)   # 5 - 5
        expect(comp.account).to eq(90)  # 100 - 10
        expect(betting.pot).to eq(15)
      end

      it 'settle_draw возвращает каждому его фактическую ставку' do
        betting.place(user, comp)
        betting.settle(:double_bust, user, comp)

        expect(user.account).to eq(5)   # 5 - 5 + 5
        expect(comp.account).to eq(100) # 100 - 10 + 10
        expect(betting.pot).to eq(0)
      end
    end
  end

  describe '#settle' do
    before { betting.place(user, comp) }

    context 'когда выиграл игрок' do
      it 'выплачивает игроку весь пот' do
        betting.settle(:user, user, comp)
        # 100 - ставка 10 + выигрыш 20
        expect(user.account).to eq(110)
      end

      it 'обнуляет пот' do
        betting.settle(:user, user, comp)
        expect(betting.pot).to eq(0)
      end
    end

    context 'когда выиграл дилер' do
      it 'выплачивает дилеру весь пот' do
        betting.settle(:comp, user, comp)
        # 100 - ставка 10 + выигрыш 20
        expect(comp.account).to eq(110)
      end

      it 'обнуляет пот' do
        betting.settle(:comp, user, comp)
        expect(betting.pot).to eq(0)
      end
    end

    context 'когда ничья' do
      it 'делит пот пополам между игроками' do
        betting.settle(:dead_heat, user, comp)
        # 100 - ставка 10 + половина pot (10)
        expect(user.account).to eq(100)
        expect(comp.account).to eq(100)
      end

      it 'обнуляет пот' do
        betting.settle(:dead_heat, user, comp)
        expect(betting.pot).to eq(0)
      end
    end

    context 'когда оба перебрали' do
      it 'возвращает игроку его ставку' do
        betting.settle(:double_bust, user, comp)
        expect(user.account).to eq(100)
      end

      it 'возвращает дилеру его ставку' do
        betting.settle(:double_bust, user, comp)
        expect(comp.account).to eq(100)
      end

      it 'обнуляет пот: банк не переносится в следующий раунд' do
        betting.settle(:double_bust, user, comp)
        expect(betting.pot).to eq(0)
      end
    end
  end
end
