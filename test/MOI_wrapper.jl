# MathOptInterface conformance suite, run against Algencan.
#
# Algencan has no MOI wrapper of its own. It is an NLPModels solver, and JuMP
# reaches it through `NLPModelsJuMP.Optimizer`, the generic MOI wrapper for any
# `SolverCore.AbstractOptimizationSolver`:
#
#     model = Model(NLPModelsJuMP.Optimizer)
#     set_attribute(model, "solver", NLPModelsAlgencan.AlgencanSolver)
#
module TestMOI

using Test
import MathOptInterface as MOI
using NLPModelsJuMP: NLPModelsJuMP
using NLPModelsAlgencan: NLPModelsAlgencan

# Attributes that `NLPModelsJuMP.Optimizer` does not implement. Duals are the
# notable one: Algencan returns multipliers, but the wrapper does not yet map
# them onto MOI's constraint duals.
const EXCLUDED_ATTRIBUTES = Any[MOI.ConstraintBasisStatus,
                                MOI.VariableBasisStatus,
                                MOI.ConstraintName,
                                MOI.VariableName,
                                MOI.ObjectiveBound,
                                MOI.SolverVersion,
                                MOI.DualObjectiveValue,
                                MOI.ConstraintDual]

const EXCLUDED_TESTS = [
                        # ---------------------------------------------------------------------
                        # No global infeasibility or unboundedness certificate.
                        #
                        # Algencan is a local augmented-Lagrangian method. When it stops at a
                        # stationary point of the infeasibility measure it reports
                        # `LOCALLY_INFEASIBLE`, including for this unbounded LP.
                        r"^test_linear_DUAL_INFEASIBLE$",

                        # NLPModelsJuMP 0.15 reports UNKNOWN_RESULT_STATUS for an infeasible primal.
                        r"^test_conic_NormInfinityCone_INFEASIBLE$",
                        r"^test_conic_NormOneCone_INFEASIBLE$",

                        # ---------------------------------------------------------------------
                        # Converges to an infeasible stationary point from the starting point the
                        # test supplies: `LOCALLY_INFEASIBLE` where `LOCALLY_SOLVED` is expected.
                        # Again a property of local optimization, not a wrong answer.
                        r"^test_quadratic_SecondOrderCone_basic$",
                        r"^test_quadratic_nonconvex_constraint_basic$"]

function test_runtests()
    model = MOI.instantiate(NLPModelsJuMP.Optimizer; with_bridge_type=Float64)
    MOI.set(model, MOI.RawOptimizerAttribute("solver"), NLPModelsAlgencan.AlgencanSolver)
    MOI.set(model, MOI.Silent(), true)  # comment out to see Algencan's own output
    config = MOI.Test.Config(; atol=1e-4, rtol=1e-4,
                             optimal_status=MOI.LOCALLY_SOLVED,
                             infeasible_status=MOI.LOCALLY_INFEASIBLE,
                             exclude=EXCLUDED_ATTRIBUTES)
    MOI.Test.runtests(model, config; exclude=EXCLUDED_TESTS)
    return
end

function runtests()
    for name in names(@__MODULE__; all=true)
        if startswith("$(name)", "test_")
            @testset "$(name)" begin
                getfield(@__MODULE__, name)()
            end
        end
    end
    return
end

end  # module

TestMOI.runtests()
