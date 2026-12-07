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

      it 'settle(:double_bust) возвращает каждому его фактическую ставку' do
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
      it 'возвращает каждому его фактическую ставку' do
        betting.settle(:dead_heat, user, comp)
        # 100 - ставка 10 + возврат ставки 10
        expect(user.account).to eq(100)
        expect(comp.account).to eq(100)
      end

      it 'обнуляет пот' do
        betting.settle(:dead_heat, user, comp)
        expect(betting.pot).to eq(0)
      end

      # Регресс: при разных ставках pot / 2 терял деньги на нечётном поте.
      context 'при ставках 5 / 10' do
        let(:user) { BlackJack::User.new(5) }
        let(:comp) { BlackJack::Computer.new(100) }

        it 'возвращает 5 и 100, а не 7 / 97' do
          betting.settle(:dead_heat, user, comp)
          expect(user.account).to eq(5)
          expect(comp.account).to eq(100)
        end
      end

      context 'при ставках 10 / 3' do
        let(:user) { BlackJack::User.new(100) }
        let(:comp) { BlackJack::Computer.new(3) }

        it 'возвращает 100 и 3, а не 96 / 6' do
          betting.settle(:dead_heat, user, comp)
          expect(user.account).to eq(100)
          expect(comp.account).to eq(3)
        end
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

  describe 'инвариант: деньги сохраняются после settle' do
    let(:user) { BlackJack::User.new(5) }
    let(:comp) { BlackJack::Computer.new(100) }

    %i[user comp dead_heat double_bust].each do |winner|
      it "при #{winner}: сумма счетов равна сумме до раунда, pot обнулён" do
        total_before = user.account + comp.account

        betting.place(user, comp)
        betting.settle(winner, user, comp)

        expect(user.account + comp.account).to eq(total_before)
        expect(betting.pot).to eq(0)
      end
    end
  end

  describe 'settle без place' do
    it 'не падает и не меняет счета' do
      expect { betting.settle(:dead_heat, user, comp) }.not_to raise_error
      expect(user.account).to eq(100)
      expect(comp.account).to eq(100)
      expect(betting.pot).to eq(0)
    end
  end
end
