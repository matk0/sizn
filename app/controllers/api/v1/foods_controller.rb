module Api
  module V1
    class FoodsController < BaseController
      def index
        @fruits = Food.in_season(Time.now.month).where(kind: "fruit")
        @vegetables = Food.in_season(Time.now.month).where(kind: "vegetable")
      end

      def show
        @food = Food.find(params[:id])
      end
    end
  end
end