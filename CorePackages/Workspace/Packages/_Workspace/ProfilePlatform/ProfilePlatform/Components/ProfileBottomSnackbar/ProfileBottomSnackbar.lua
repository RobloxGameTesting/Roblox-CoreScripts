local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local AppBlox = require(parent.AppBlox)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local SnackbarWrapper = AppBlox.SnackbarWrapper
local View = Foundation.View
local useOverlay = Foundation.Hooks.useOverlay
local useTokens = Foundation.Hooks.useTokens

local function ProfileBottomSnackbar(props)
	local overlay = useOverlay()
	local tokens = useTokens()

	local onClose = props.onClose
	local closeSnackbar = React.useCallback(function()
		onClose()
	end, { onClose, props.shownAt })

	if overlay == nil then
		return nil
	end

	return ReactRoblox.createPortal(
		React.createElement(
			View,
			{ tag = "size-full", ZIndex = 999 },
			{
				Snackbar = React.createElement(SnackbarWrapper, {
					titleText = props.titleText,
					closeSnackbar = closeSnackbar,
					Position = UDim2.new(0.5, 0, 1, -tokens.Padding.Large),
					AnchorPoint = Vector2.new(0.5, 1),
					autoDismissDelaySeconds = 3,
					hideCloseAffordance = true,
					dismissSwipeDirection = Enum.SwipeDirection.Down,
				}),
			}
		),
		overlay
	)
end

return React.memo(ProfileBottomSnackbar)