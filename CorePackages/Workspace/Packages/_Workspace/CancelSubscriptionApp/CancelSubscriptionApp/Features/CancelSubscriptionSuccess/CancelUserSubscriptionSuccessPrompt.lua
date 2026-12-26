local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Toast = UIBlox.App.Dialog.Toast
local useLocalization = require(parent.Localization).Hooks.useLocalization
local iconslogoblock = UIBlox.App.ImageSet.Images["icons/logo/block"]

local v = { heading = "CoreScripts.CancelUserSubscriptionPrompt.SuccessPrompt.Heading" }

local function CancelUserSubscriptionSuccessPrompt(props)
	local localization = useLocalization(v)
	return React.createElement(Toast, {
		toastContent = {
			toastTitle = localization.heading,
			iconImage = iconslogoblock,
			onAppeared = function() end,
			onDismissed = props.onDismissed or function() end,
			swipeUpDismiss = true,
		},
		anchorPoint = Vector2.new(0.5, 0),
		duration = 3,
		layoutOrder = 1,
		position = UDim2.new(0.5, 0, 0, 20),
		size = UDim2.new(0.5, -24, 0, 0),
		show = true,
	})
end

return CancelUserSubscriptionSuccessPrompt