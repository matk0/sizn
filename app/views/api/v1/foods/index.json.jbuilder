json.fruits do
  json.array! @fruits, partial: 'api/v1/foods/food', as: :food
end

json.vegetables do
  json.array! @vegetables, partial: 'api/v1/foods/food', as: :food
end