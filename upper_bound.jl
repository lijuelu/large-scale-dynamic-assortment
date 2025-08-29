function upperbound_free(I::Instance, arrivals::Vector{Int64})
  #=
  Upper bound with non-fixed inventory. Inventory changes for every arrvial sequence.
  =#
  
  profit_matrix = zeros(Float64,(I.nb_cst_type, I.nb_prod))
  for i = 1:I.nb_prod
      profit_matrix[:,i] = I.consideration_sets[:,i] .* I.prices[i]
  end

  indices = zeros(Int64, I.nb_prod)
  for cust = 1:length(arrivals)
      ctype = arrivals[cust]
      max_profit = findmax(profit_matrix[ctype,:])
      accept = max_profit[1]
      prod = max_profit[2]
      # In case the customer doesn't want any SKU, i.e., consideration set = 0.
      if accept != 0
          indices[prod] = indices[prod] + 1
      end
  end
  
  sold = zeros(Int64, I.nb_prod)
  for i = reverse(1:I.nb_prod)
      if sum(sold) < I.capacity
          if sum(sold) + indices[i] < I.capacity
              sold[i] = indices[i]
          else
              sold[i] = I.capacity - sum(sold)
          end
      end
  end
  
  revenue = sum(I.prices .* sold)
  
  return(revenue)
end