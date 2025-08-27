# large-scale-dynamic-assortment
This directory provides an implementation of the greedy-like algorithm developed in *An Efficient Algorithm for Large-Scale Dynamic Assortment Planning Problems*.

We are grateful to Prof. Ali Aouad for kindly sharing the Julia code of their algorithm developed in Approximation Algorithms for Dynamic Assortment Optimization Models, which allowed us to perform the comparison. Our implementation largely follows the structure of his code. The original code is available at the following repository: [DynamicNP](https://github.com/ma-aouad/DynamicNP).


## Environment & Dependencies

This code was developed and tested using **Julia 1.7.3**.

### Key Libraries Used

- `NPZ` – for reading/writing NumPy files

- `Distributions` – for probability distributions

- `Base.Cartesian` – for Cartesian indexing and iteration macros

- `Random` – for random number generation

- `LinearAlgebra` – for matrix operations

- `StatsBase` – for basic statistical functions

- `DataStructures` – for advanced data structures

- `SparseArrays` – for handling sparse matrices

- `DelimitedFiles` – for reading/writing delimited text files


## Code Structure and Attribution

The experimental code is organized into several functional blocks:

**1. Instance Generation**

  - Origin: Prof. Ali Aouad’s code (with minor syntax updates for Julia 1.7.3).

  - Purpose: Generates problem instances and defines the Instance struct, which describes the parameters of each dynamic assortment problem (number of products, customer types, demand distribution, and choice model).

  - Not provided here: please refer to the original repository [DynamicNP](https://github.com/ma-aouad/DynamicNP), file `instancegen.jl`.

**2. Our Algorithm**

  - Implements our greedy-like algorithm for dynamic assortment planning.

  - Provided in this repository, file `gl_alg.jl`.

**3. Prof. Aouad's Algorithm**

  - Origin: Prof. Ali Aouad's code (with syntax updates for Julia 1.7.3).

  - Used to benchmark our algorithm against the method in *Approximation Algorithms for Dynamic Assortment Optimization Models*.

  - Not provided here: please refer to the original repository [DynamicNP](https://github.com/ma-aouad/DynamicNP), file `approx.jl`.

**4. Upper Bound**

  - Our implementation of an upper bound on the expected revenue.

  - Used to evaluate our algorithm's performance against a theoretical benchmark.

  - Provided in this repository, file `upper_bound.jl`.

**5. Customer Classes**

  - Our implementation for generating customer preference structures (consideration sets and rankings).

  - Provided in this repository, file `cust_classes.jl`.

**6. Main Experiment Runner**

  - Coordinates the experiments by generating instances, running both algorithms, and collecting performance metrics.

  - Largely follows Prof. Aouad's structure but adapted to include our algorithm, the upper bound, and the customer class generator.

  - Provided in this repository, file `run_experiments.jl`.

### Important Note on the Instance Struct

The `Instance` struct is originally defined by Prof. Aouad and is central to both algorithms. As explained in the [DynamicNP repository](https://github.com/ma-aouad/DynamicNP):
> "Instance is the user-instantiated type, describing the parameters of each generated instance of the dynamic assortment problem: number of products, customer types, distribution of the number of arrivals, and choice model."

Since our implementation builds upon this structure, it is used throughout the code.

## Detailed Experiment Results

This repository also includes the detailed experiment results for each instance. These results can be found in the file `results_instances.xlsx` and correspond to the experiments described in the paper.
