module NLPModelsAlgencanNLPModelsJuMPExt

import MathOptInterface as MOI
import NLPModelsAlgencan
import NLPModelsJuMP

function __init__()
    optimizer = MOI.OptimizerWithAttributes(NLPModelsJuMP.Optimizer,
                                            "solver" => NLPModelsAlgencan.AlgencanSolver)
    setglobal!(NLPModelsAlgencan, :Optimizer, optimizer)
    return
end

end
