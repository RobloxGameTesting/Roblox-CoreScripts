local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Responsive = require(parent.Responsive)

local Snackbar_DEPRECATED = Foundation.Snackbar_DEPRECATED

local function AutoDismissSnackbar(props)
	local overlay = Foundation.Hooks.useOverlay()
	local tokens = Foundation.Hooks.useTokens()

	local isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional

	React.useEffect(function()
		local thread = task.delay(props.autoDismissSeconds, props.onClose)
		return function()
			task.cancel(thread)
		end
	end, { props.autoDismissSeconds, props.onClose })

	if overlay == nil then
		return nil
	end

	return ReactRoblox.createPortal(
		React.createElement(Snackbar_DEPRECATED, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -tokens.Padding.XLarge),
			ZIndex = 999,
			title = props.title,
			action = props.action,
			onClose = if isDirectional then nil else props.onClose,
			testId = props.testId,
		}),
		overlay
	)
end

return AutoDismissSnackbar