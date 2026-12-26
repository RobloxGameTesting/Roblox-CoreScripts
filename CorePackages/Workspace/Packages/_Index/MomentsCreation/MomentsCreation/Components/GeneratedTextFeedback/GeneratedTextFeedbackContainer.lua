local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)

local GeneratedTextFeedbackView = require(script.Parent.GeneratedTextFeedbackView)
local useGeneratedTextFeedbackViewModel = require(script.Parent.useGeneratedTextFeedbackViewModel)

local function GeneratedTextFeedbackContainer(p)
	local generatedTextFeedbackViewModel = useGeneratedTextFeedbackViewModel(p)
	return React.createElement(GeneratedTextFeedbackView, generatedTextFeedbackViewModel)
end

return GeneratedTextFeedbackContainer