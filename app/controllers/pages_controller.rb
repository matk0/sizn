class PagesController < ApplicationController
  def home
    @fruits = Food.in_season(Time.now.month).where(kind: "fruit")
    @vegetables = Food.in_season(Time.now.month).where(kind: "vegetable")
  end
end
