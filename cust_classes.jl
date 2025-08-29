# Generate customer preference structures (consideration sets and rankings)

##############################################################################
# Random customer preference
##############################################################################


# Setting 1: Preference list length = 1
function cust_classes_1(nb_prods::Int64, nb_cst_type::Int64, length::Int64)
    Cset = zeros(Bool,nb_cst_type,nb_prods)
    rankings = zeros(Float64, nb_cst_type, nb_prods)

    Cset[diagind(Cset)] .= 1
    rankings = float.(Cset)

    return(Cset, rankings)
end


# Setting 2&3: Random preference list length, 3 popularity cases
function cust_classes_2_3(nb_prods::Int64, nb_cst_type::Int64, most_likely_length::Int64)

    # Compute choice set and rankings for different customer type structures
    Cset_all = zeros(Bool,3,nb_cst_type, nb_prods) # case j = Cset_all[j,:,:]
    rankings_all = zeros(Float64,3,nb_cst_type, nb_prods)
    fav_probs = (undef, 0, nb_prods)

    # Case1: uniform distribution
    fav_prob_uni = zeros(Float64, nb_prods)
    fav_prob_uni = fav_prob_uni .+ (1/nb_prods)

    # Case2: beta-binomial distribution (0.25,1)
    fav_prob_bb_asy = pdf(BetaBinomial(nb_prods-1, 0.25, 1))
    fav_prob_bb_asy = shuffle(fav_prob_bb_asy) # Prices of SKUs are sorted from cheapest to most expensive, so shuffle probabilites

    # Case3: beta-binomial distribution (0.25,0.25)
    fav_prob_bb_sym = pdf(BetaBinomial(nb_prods-1, 0.25, 0.25))
    fav_prob_bb_sym = shuffle(fav_prob_bb_sym) # Prices of SKUs are sorted from cheapest to most expensive, so shuffle probabilites

    # Each row is one case. case i = fav_probs[i,:]
    fav_probs = [transpose(fav_prob_uni); transpose(fav_prob_bb_asy); transpose(fav_prob_bb_sym)]

    for j = 1:3
        Cset = zeros(Bool, nb_cst_type, nb_prods); # consideration set
        rankings = zeros(Float64, nb_cst_type, nb_prods);

        # create nb_cst_type preference lists
        pref_lists = Array{Array{Int64,1},1}()
        for i = 1:nb_cst_type
            length = sample(1:nb_prods, Weights(pdf(Binomial(nb_prods-1, (most_likely_length/nb_prods)))), 1, replace=true)[1]
            pref_list = sample(1:nb_prods, Weights(fav_probs[j,:]), length, replace=false)
            push!(pref_lists, pref_list)
        end

        # transform the preference lists to consideration sets and rankings
        for i = 1:nb_cst_type
            Cset[i,pref_lists[i]] .= 1
            for (ranking_SKU,SKU) in enumerate(pref_lists[i])
                rankings[i,SKU] = nb_prods + 1 - ranking_SKU
            end
        end

        Cset_all[j,:,:] = Cset
        rankings_all[j,:,:] = rankings
    end

    return(Cset_all, rankings_all)
end


# Setting 4: Preference list length = 20, 3 popularity cases
function cust_classes_4(nb_prods::Int64, nb_cst_type::Int64, length::Int64)

    # Compute choice set and rankings for different customer type structures
    Cset_all = zeros(Bool,3,nb_cst_type, nb_prods) # case j = Cset_all[j,:,:]
    rankings_all = zeros(Float64,3,nb_cst_type, nb_prods)
    fav_probs = (undef, 0, nb_prods)

    # Case1: uniform distribution
    fav_prob_uni = zeros(Float64, nb_prods)
    fav_prob_uni = fav_prob_uni .+ (1/nb_prods)

    # Case2: beta-binomial distribution (0.25,1)
    fav_prob_bb_asy = pdf(BetaBinomial(nb_prods-1, 0.25, 1))
    fav_prob_bb_asy = shuffle(fav_prob_bb_asy)

    # Case3: beta-binomial distribution (0.25,0.25)
    fav_prob_bb_sym = pdf(BetaBinomial(nb_prods-1, 0.25, 0.25))
    fav_prob_bb_sym = shuffle(fav_prob_bb_sym)

    # Each row is one case. case i = fav_probs[i,:]
    fav_probs = [transpose(fav_prob_uni); transpose(fav_prob_bb_asy); transpose(fav_prob_bb_sym)]

    for j = 1:3
        Cset = zeros(Bool, nb_cst_type, nb_prods); # consideration set
        rankings = zeros(Float64, nb_cst_type, nb_prods);

        # create nb_cst_type preference lists
        pref_lists = Array{Array{Int64,1},1}()
        for i = 1:nb_cst_type
            pref_list = sample(1:nb_prods, Weights(fav_probs[j,:]), length, replace=false)
            push!(pref_lists, pref_list)
        end

        # transform the preference lists to consideration sets and rankings
        for i = 1:nb_cst_type
            Cset[i,pref_lists[i]] .= 1
            for (ranking_SKU,SKU) in enumerate(pref_lists[i])
                rankings[i,SKU] = length + 1 - ranking_SKU
            end
        end

        Cset_all[j,:,:] = Cset
        rankings_all[j,:,:] = rankings
    end

    return(Cset_all, rankings_all)
end



##############################################################################
# Worst-case preference patterns
##############################################################################


# Setting i: Nested preference.
function cust_classes_i(nb_prods::Int64, nb_cst_type::Int64, length::Int64)
    Cset = zeros(Bool,nb_cst_type,nb_prods)
    rankings = zeros(Float64, nb_cst_type, nb_prods)

    for i = 1:nb_cst_type
        Cset[i,1:i-1] .= 1
    end

    for i = 1:nb_prod
        rankings[:,i] .= nb_prod + 1 - i
    end

    rankings = rankings .* Cset

    return(Cset, rankings)
end


# Setting ii: Strict preference within a random consideration set. - Fixed preference list length
function cust_classes_ii_fixed(nb_prods::Int64, nb_cst_type::Int64, length::Int64, large_number::Int64=100000)
    Cset = zeros(Bool,nb_cst_type,nb_prods)
    rankings = zeros(Float64, nb_cst_type, nb_prods)

    # generate consideration sets
    acceptable_all_types = Array{Array{Int64,1},1}()
    for i=1:large_number
        while size(acceptable_all_types)[1] < nb_cst_type
            acceptable = sample(1:nb_prods, length, replace=false)
            # make sure the consideration sets don't repeat
            repeat = map(x -> issetequal(acceptable,x), acceptable_all_types)
            if sum(repeat) != 1
                push!(acceptable_all_types,acceptable)
            end
        end
    end
    for i=1:nb_cst_type
        Cset[i,acceptable_all_types[i]] .= 1
    end

    # generate rankings based on the consideration sets
    for i = 1:nb_prods
        rankings[:,i] .= nb_prods + 1 - i
    end
    rankings = rankings .* Cset

    return(Cset, rankings)
end

# Setting ii: Strict preference within a random consideration set. - Random preference list length
function cust_classes_ii_rand(nb_prods::Int64, nb_cst_type::Int64, most_likely_length::Int64, large_number::Int64=100000)
    Cset = zeros(Bool,nb_cst_type,nb_prods)
    rankings = zeros(Float64, nb_cst_type, nb_prods)

    # generate consideration sets
    acceptable_all_types = Array{Array{Int64,1},1}()
    for i=1:large_number
        while size(acceptable_all_types)[1] < nb_cst_type
            length = sample(1:nb_prods, Weights(pdf(Binomial(nb_prods-1, (most_likely_length/nb_prods)))), 1, replace=true)[1]
            acceptable = sample(1:nb_prods, length, replace=false)
            # make sure the consideration sets don't repeat
            repeat = map(x -> issetequal(acceptable,x), acceptable_all_types)
            if sum(repeat) != 1
                push!(acceptable_all_types,acceptable)
            end
        end
    end
    for i=1:nb_cst_type
        Cset[i,acceptable_all_types[i]] .= 1
    end

    # generate rankings based on the consideration sets
    for i = 1:nb_prods
        rankings[:,i] .= nb_prods + 1 - i
    end
    rankings = rankings .* Cset

    return(Cset, rankings)
end


# Setting iii: Random with a tendency to prefer cheaper products. - Fixed preference list length
function cust_classes_iii_fixed(nb_prods::Int64, nb_cst_type::Int64, length::Int64, large_number::Int64=100000)

    # Case2: beta-binomial distribution (0.25,1)
    fav_prob_bb_asy = pdf(BetaBinomial(nb_prods-1, 0.25, 1))

    Cset = zeros(Bool, nb_cst_type, nb_prods); # consideration set
    rankings = zeros(Float64, nb_cst_type, nb_prods);

    # create nb_cst_type preference lists
    pref_lists = Array{Array{Int64,1},1}()
    for i = 1:large_number
        while size(pref_lists)[1] < nb_cst_type
            pref_list = sample(1:nb_prods, Weights(fav_prob_bb_asy), length, replace=false)
            # make sure the consideration sets don't repeat
            repeat = map(x -> issetequal(pref_list,x), pref_lists)
            push!(pref_lists, pref_list)
        end
    end

    # transform the preference lists to consideration sets and rankings
    for i = 1:nb_cst_type
        Cset[i,pref_lists[i]] .= 1
        for (ranking_SKU,SKU) in enumerate(pref_lists[i])
            rankings[i,SKU] = nb_prods + 1 - ranking_SKU
        end
    end

    return(Cset, rankings)
end

# Setting iii: Random with a tendency to prefer cheaper products. - Random preference list length
function cust_classes_iii_rand(nb_prods::Int64, nb_cst_type::Int64, most_likely_length::Int64, large_number::Int64=100000)

    # Case2: beta-binomial distribution (0.25,1)
    fav_prob_bb_asy = pdf(BetaBinomial(nb_prods-1, 0.25, 1))

    Cset = zeros(Bool, nb_cst_type, nb_prods); # consideration set
    rankings = zeros(Float64, nb_cst_type, nb_prods);

    # create nb_cst_type preference lists
    pref_lists = Array{Array{Int64,1},1}()
    for i = 1:large_number
        while size(pref_lists)[1] < nb_cst_type
            length = sample(1:nb_prods, Weights(pdf(Binomial(nb_prods-1, (most_likely_length/nb_prods)))), 1, replace=true)[1]
            pref_list = sample(1:nb_prods, Weights(fav_prob_bb_asy), length, replace=false)
            # make sure the consideration sets don't repeat
            repeat = map(x -> issetequal(pref_list,x), pref_lists)
            push!(pref_lists, pref_list)
        end
    end

    # transform the preference lists to consideration sets and rankings
    for i = 1:nb_cst_type
        Cset[i,pref_lists[i]] .= 1
        for (ranking_SKU,SKU) in enumerate(pref_lists[i])
            rankings[i,SKU] = nb_prods + 1 - ranking_SKU
        end
    end

    return(Cset, rankings)
end
