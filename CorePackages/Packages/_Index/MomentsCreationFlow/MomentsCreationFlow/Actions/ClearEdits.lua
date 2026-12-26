local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local Rodux = require(parent.Rodux)

local CreationFlowState = require(MomentsCreationFlow.Enums.CreationFlowState)

return Rodux.makeActionCreator(script.Name, function(newState)
	return { newState = newState }
end)