local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDeviceInsets = require(parent.Responsive).useDeviceInsets
local shouldUseDeviceSafeInsets = require(parent.Display).shouldUseDeviceSafeInsets

local FFlagFixOverlayTopInsetForDeviceSafeInsets = require(parent.SharedFlags).FFlagFixOverlayTopInsetForDeviceSafeInsets
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local Snackbar_DEPRECATED = Foundation.Snackbar_DEPRECATED
local useScaledValue = Foundation.Hooks.useScaledValue
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local function SnackbarWrapper(props)
	React.useEffect(function()
		local thread

		if props.autoDismissDelaySeconds then
			thread = task.delay(props.autoDismissDelaySeconds, props.closeSnackbar)
		end

		return function()
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end
	end, { props.closeSnackbar, props.autoDismissDelaySeconds })

	local dismissSwipeDirection = if FFlagTrustedFriendStarEnabled then props.dismissSwipeDirection else nil
	local callback = React.useCallback(function(_, p)
		if p == (dismissSwipeDirection or Enum.SwipeDirection.Up) then
			props.closeSnackbar()
		end
	end, { props.closeSnackbar, dismissSwipeDirection })

	local action
	if props.buttonText and props.onButtonActivated then
		action = { text = props.buttonText, onActivated = props.onButtonActivated }
	end

	local result = useSelector(function(p)
		return p.GlobalGuiInset or { left = 0, top = 0, right = 0, bottom = 0 }
	end)

	local result2 = useSelector(function(p)
		return p.TopBar.statusBarHeight
	end)
	local top = 0
	if FFlagFixOverlayTopInsetForDeviceSafeInsets then
		local deviceInsets = useDeviceInsets()
		top = if shouldUseDeviceSafeInsets then deviceInsets.top else 0
	end

	local scaledValue = useScaledValue(20)
	local position = props.Position or UDim2.new(0.5, 0, 0, scaledValue + result.top + result2 + top)

	return React.createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0),
		Position = position,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Selectable = false,
		Active = true,
		[React.Event.TouchSwipe] = callback,
	}, {
		React.createElement(Snackbar_DEPRECATED, {
			title = props.titleText,
			icon = props.icon,
			action = action,
			onClose = if props.hideCloseAffordance then nil else props.closeSnackbar,
		}),
	})
end

return React.memo(SnackbarWrapper)