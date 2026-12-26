local InteractionFeedback = script:FindFirstAncestor("InteractionFeedback")
local parent = InteractionFeedback.Parent
local feedbackManagerInjectionContext = require(parent.UIBlox).Core.Control.FeedbackManagerInjectionContext
local React = require(parent.React)
local useTriggerFeedback = require(script.Parent.useTriggerFeedback)

local function FeedbackManagerInjectionContextProvider(props)
	local triggerFeedback = useTriggerFeedback()
	return React.createElement(feedbackManagerInjectionContext.Provider, { value = triggerFeedback }, props.children)
end

return FeedbackManagerInjectionContextProvider