local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(feedbackFlowState)
	return { feedbackFlowState = feedbackFlowState }
end)