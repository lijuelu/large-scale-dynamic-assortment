function run_experiments(distribution_type::String,model_type::String,logs::Bool=false)
    M = 200 # Maximum number of customer arrivals
    prods = 50 # Number of products
    types = 160 # Number of customer types
    cap = 80 # Capacity
    most_likely_length = 3 # Average preference list length
    num_instances = 30

    time = zeros(3,4,num_instances+1)
    sol = zeros(3,3,num_instances+1)

    for iteration = 1:num_instances

        println(iteration)

        I = Instance(prods,types,M,cap)
        Initialization_cdf!(I,distribution_type)
        Initialization!(I,model_type)

        customers = cust_classes(prods, types, most_likely_length)
        Csets = customers[1]
        rankings = customers[2]

        for j = 1:3
            I.consideration_sets = Csets[j,:,:]
            I.rankings = rankings[j,:,:]

            output = general_approx(I)
            println("Aouad",output)
            time[j,1,iteration] = output[2]
            sol[j,1,iteration] = output[1]

            output = our_alg(I)
            time[j,2,iteration] = output[2]
            time[j,3,iteration] = output[3]
            time[j,4,iteration] = time[j,2,iteration] + time[j,3,iteration]
            sol[j,2,iteration] = output[1]
            println("Ours",output)

            sol[j,3,iteration] = sol[j,2,iteration]/sol[j,1,iteration] * 100
        end
    end

    for k=1:3
        time[k,1,num_instances+1] = sum(time[k,1,1:num_instances])/num_instances
        time[k,2,num_instances+1] = sum(time[k,2,1:num_instances])/num_instances
        time[k,3,num_instances+1] = sum(time[k,3,1:num_instances])/num_instances
        time[k,4,num_instances+1] = sum(time[k,4,1:num_instances])/num_instances
        sol[k,1,num_instances+1] = sum(sol[k,1,1:num_instances])/num_instances
        sol[k,2,num_instances+1] = sum(sol[k,2,1:num_instances])/num_instances
        sol[k,3,num_instances+1] = sum(sol[k,3,1:num_instances])/num_instances
    end

    if logs
        npzwrite(string("outputs/time.npz"),time)
        npzwrite(string("outputs/sol.npz"),sol)
    end

end


# run_experiments("Normal","General")
# for generating npz files, run the following code:
run_experiments("Normal","General",true)