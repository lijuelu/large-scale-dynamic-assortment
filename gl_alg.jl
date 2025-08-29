function our_alg(I::Instance, sample_size::Int64=1000)
    #=
    Our greedy-like algorithm based on average profit margin.
    =#

    time_start = time()

    profit_matrix = zeros(Float64,(I.nb_cst_type, I.nb_prod))
    type_distribution = Multinomial(1,I.lambdas)
    for i = 1:I.nb_prod
        profit_matrix[:,i] = I.consideration_sets[:,i] .* I.prices[i]
    end

    function assignment_inst(profit_matrix)
        #=
        For each instance, assign the acceptable product that yields max profit to each customer
        return indices = { max index of SKU1, max index of SKU2, ..., max index of SKUn}
        ONLY WORKS FOR the case where the price of each SKU is fixed, independently of customer type
        =#
        indices = zeros(Int64, I.nb_prod)
        M = findmax(I.demand_cdf .> rand())[2]
        arrivals = sample(1:I.nb_cst_type, Weights(I.lambdas), M, replace=true)
        for cust = 1:M
            ctype = arrivals[cust]
            prod = findmax(profit_matrix[ctype,:])[2]
            indices[prod] = indices[prod] + 1
        end
        return(indices)
    end


    # get the indices of all instances
    indices_all_insts = Matrix(undef, 0, I.nb_prod)
    for inst = 1:sample_size
        indices = transpose(assignment_inst(profit_matrix))
        indices_all_insts = vcat(indices_all_insts, indices)
    end

    function get_av_pm(SKU, index, indices_all_insts)
        freq = count(i->(i>=index), indices_all_insts[:,SKU])
        avpm = I.prices[SKU] * freq / sample_size
        return avpm
    end

    # create tuples of {SKU, index, average profit margin}
    av_tuples = Matrix(undef, 0, 3)
    for SKU = 1:I.nb_prod
        max_index = findmax(indices_all_insts[:,SKU])[1]
        for index = 1:max_index
            avpm = get_av_pm(SKU, index, indices_all_insts)
            av_tuple = [SKU index avpm]
            av_tuples = vcat(av_tuples, av_tuple)
        end
    end

    # get the sorted and capped SKU list
    sorted_tuples = av_tuples[sortperm(av_tuples[:, 3], rev=true), :]
    capped_sorted_tuples = sorted_tuples[1:min(I.capacity, size(sorted_tuples)[1]), :]

    # get inventory policies
    inventory = zeros(Int64, I.nb_prod)
    for SKU = 1:I.nb_prod
        inventory[SKU] = count(i->(i==SKU), capped_sorted_tuples[:, 1])
    end

    time_end = time()
    time_ranking_list = time_end - time_start

    revenue = eval_revenue(I, inventory)
    time_compute_revenue = time()
    time_stage_two = time_compute_revenue - time_end

    return(revenue, time_ranking_list, time_stage_two)
end
