module FoodsHelper
  def get_month_names(months)
    month_names = [
      'Január', 'Február', 'Marec', 'Apríl', 'Máj', 'Jún',
      'Júl', 'August', 'September', 'Október', 'November', 'December'
    ]
    months.map { |month| month_names[month - 1] }.join(', ')
  end
end
