module TestMOI

using Test
using JuMP
import MathOptInterface as MOI
import NLPModelsAlgencan
import NLPModelsJuMP

@testset "JuMP interface test" begin
    model = Model(NLPModelsAlgencan.Optimizer)
    set_silent(model)
    @variable(model, x >= 0)
    upper = @constraint(model, x <= 1)
    @objective(model, Min, (x + 1)^2)
    optimize!(model)

    @test value.(x) ≈ 0.0
    @test dual(LowerBoundRef(x)) ≈ 2

    center = pi
    @objective(model, Min, (x - center)^2)
    optimize!(model)
    @test value.(x) ≈ 1
    @test dual(upper) ≈ 2 * (1 - center)
    center = pi / 10
    @objective(model, Min, (x - center)^2)
    optimize!(model)
    @test value.(x) ≈ center
    @test iszero(dual(upper))
end

@testset "MOI conformance" begin
    model = MOI.instantiate(NLPModelsAlgencan.Optimizer; with_bridge_type=Float64)
    MOI.set(model, MOI.Silent(), true)
    config = MOI.Test.Config(; atol=1e-4, rtol=1e-4,
                             optimal_status=MOI.LOCALLY_SOLVED,
                             infeasible_status=MOI.LOCALLY_INFEASIBLE,
                             exclude=Any[MOI.ConstraintBasisStatus, MOI.VariableBasisStatus,
                                         MOI.ConstraintName, MOI.VariableName,
                                         MOI.ObjectiveBound, MOI.SolverVersion,
                                         MOI.DualObjectiveValue])
    exclude = [
               # Algencan reports local infeasibility on this unbounded LP.
               r"^test_linear_DUAL_INFEASIBLE$",
               # The zero start leads to an infeasible stationary point.
               r"^test_quadratic_SecondOrderCone_basic$",
               r"^test_quadratic_nonconvex_constraint_basic$"]
    MOI.Test.runtests(model, config; exclude)
end

end
