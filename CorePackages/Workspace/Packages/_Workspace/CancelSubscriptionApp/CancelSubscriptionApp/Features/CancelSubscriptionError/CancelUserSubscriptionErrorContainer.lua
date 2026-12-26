local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local React = require(parent.React)
local CancelUserSubscriptionErrorPrompt = require(script.Parent.CancelUserSubscriptionErrorPrompt)

local useCancelUserSubscriptionErrorPromptProps = require(script.Parent.useCancelUserSubscriptionErrorPromptProps)

local function CancelUserSubscriptionErrorContainer()
	local cancelUserSubscriptionErrorPromptProps = useCancelUserSubscriptionErrorPromptProps()
	return React.createElement(CancelUserSubscriptionErrorPrompt, cancelUserSubscriptionErrorPromptProps)
end

return CancelUserSubscriptionErrorContainer