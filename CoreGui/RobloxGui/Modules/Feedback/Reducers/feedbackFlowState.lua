local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)

local Package = script.Parent.Parent

local Constants = require(Package.Resources.Constants)

local SetFeedbackFlowState = require(Package.Actions.SetFeedbackFlowState)
local SetFeedbackReason = require(Package.Actions.SetFeedbackReason)

return Rodux.createReducer({
	feedbackFlowState = Constants.State.Default,
	feedbackReason = 0,
}, {
	[SetFeedbackFlowState.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { feedbackFlowState = p2.feedbackFlowState })
	end,
	[SetFeedbackReason.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { feedbackReason = p2.feedbackReason })
	end,
})