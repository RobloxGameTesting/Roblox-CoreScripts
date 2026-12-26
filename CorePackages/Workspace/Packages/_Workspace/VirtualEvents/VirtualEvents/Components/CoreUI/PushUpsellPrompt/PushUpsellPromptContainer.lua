local VirtualEvents = script:FindFirstAncestor("VirtualEvents")
local parent = VirtualEvents.Parent
local React = require(parent.React)

local PushUpsellPromptView = require(script.Parent.PushUpsellPromptView)
local usePushUpsellPromptViewModel = require(script.Parent.usePushUpsellPromptViewModel)

local function PushUpsellPromptContainer(player)
	local pushUpsellPromptViewModel = usePushUpsellPromptViewModel(player)
	return React.createElement(PushUpsellPromptView, pushUpsellPromptViewModel)
end

return PushUpsellPromptContainer