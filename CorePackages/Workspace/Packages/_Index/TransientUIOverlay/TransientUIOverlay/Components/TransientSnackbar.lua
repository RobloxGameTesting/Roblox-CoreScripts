local TransientUIOverlay = script:FindFirstAncestor("TransientUIOverlay")
local parent = TransientUIOverlay.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FoundationProvider = Foundation.FoundationProvider
local Snackbar_DEPRECATED = Foundation.Snackbar_DEPRECATED
local View = Foundation.View
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens

local Types = require(TransientUIOverlay.Types)

local function TransientSnackbar(props)
	local tokens = useTokens()
	local preferences = usePreferences()

	local createElement = React.createElement
	local title = props.title
	local icon = props.icon
	local action

	if props.actionText then
		action = {
			text = props.actionText,
			onActivated = props.onAction or function() end,
		}
	else
		action = nil
	end

	local props2 = {
		title = title,
		icon = icon,
		action = action, LayoutOrder = 1, testId = "transient-snackbar",
	}

	local snackbar = createElement(Snackbar_DEPRECATED, props2)

	local anchor = React.createElement(View, {
		Position = UDim2.new(0.5, 0, 1, -tokens.Padding.XLarge),
		tag = "anchor-bottom-center auto-xy",
		testId = "transient-snackbar-anchor",
	}, { Snackbar = snackbar })

	if props.colorMode ~= nil then
		return (React.createElement("Folder", nil, {
			Provider = React.createElement(FoundationProvider, {
				colorMode = props.colorMode,
				device = props.device,
				preferences = {
					preferredTextSize = preferences.preferredTextSize,
					preferredTransparency = preferences.preferredTransparency,
					reducedMotion = preferences.reducedMotion,
				},
			}, { Anchor = anchor }),
		}))
	end
	return anchor
end

return TransientSnackbar