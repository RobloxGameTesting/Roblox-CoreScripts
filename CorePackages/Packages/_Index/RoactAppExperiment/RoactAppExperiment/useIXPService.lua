local RoactAppExperiment = script:FindFirstAncestor("RoactAppExperiment")

local IXPService = game:GetService("IXPService")

local React = require(RoactAppExperiment.Parent.React)
local ExperimentContext = require(script.Parent.ExperimentContext)

local function useIXPService()
	local experiment = React.useContext(ExperimentContext)
	if experiment then
		return experiment
	end
	return IXPService
end

return useIXPService