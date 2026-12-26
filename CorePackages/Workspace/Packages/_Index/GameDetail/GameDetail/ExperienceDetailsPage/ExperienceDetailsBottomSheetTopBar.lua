local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local SharedFlags = require(parent.SharedFlags)

local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local ButtonSize = Foundation.Enums.ButtonSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local shouldUseDeviceSafeInsets = SharedFlags.FFlagFixOverlayTopInsetForDeviceSafeInsets
	and require(parent.Display).shouldUseDeviceSafeInsets

local function ExperienceDetailsBottomSheetTopBar(props)
	local tokens = props.tokens
	local navigation = props.navigation

	local state, setState = React.useBinding(0)
	local enabled, setEnabled = React.useBinding(false)

	local sum = tokens.Padding.Small + tokens.Size.Size_100

	React.useEffect(
		function()
			local current = props.sheetContentRef.current
			if not current then
				setState(0)
				return
			end

			local function updateTopBarState() -- 1 equivalent call inferred from this helper
				local difference = math.ceil(current.AbsolutePosition.Y)
					+ props.deviceInsets.top
					- props.topBarHeight
					- sum
				local clamped = math.max(props.fullH - props.briefH, 1)
				local remaining = 1 - math.clamp(difference / clamped, 0, 1)
				setState(remaining)
			end
			updateTopBarState() -- inferred equivalent call

			local absolutePositionChangedConnection = current:GetPropertyChangedSignal("AbsolutePosition")
				:Connect(updateTopBarState)

			return function()
				absolutePositionChangedConnection:Disconnect()
			end
		end,
		{ props.overlayFrame, props.deviceInsets.top, props.topBarHeight, sum, props.fullH, props.briefH }
	)

	React.useEffect(function()
		setEnabled(navigation.isFocused())

		local listener = navigation.addListener(RoactNavigation.Events.WillFocus, function()
			setEnabled(true)
		end)

		local listener2 = navigation.addListener(RoactNavigation.Events.WillBlur, function()
			setEnabled(false)
		end)

		return function()
			listener.remove()
			listener2.remove()
		end
	end, { navigation })

	return React.createElement("ScreenGui", {
		DisplayOrder = 1,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		ScreenInsets = if shouldUseDeviceSafeInsets then Enum.ScreenInsets.DeviceSafeInsets else Enum.ScreenInsets.None,
		ClipToDeviceSafeArea = false,
		Enabled = enabled,
	}, {
		TopBarCanvasGroup = React.createElement("CanvasGroup", {
			Position = UDim2.new(0, 0, 0, if shouldUseDeviceSafeInsets then -props.deviceInsets.top else 0),
			Size = UDim2.new(1, 0, 0, props.topBarHeight),
			BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
			Active = false,
			BackgroundTransparency = 0,
			GroupTransparency = if props.shouldMountAsFullView
				then 0
				else state:map(function(value)
					return 1 - value
				end),
			BorderColor3 = tokens.Color.Common.Shimmer.Color3,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, {
			TopBarOverlay = React.createElement(Foundation.View, {
				tag = "row align-y-center size-full",
				padding = {
					top = UDim.new(0, props.deviceInsets.top),
					left = UDim.new(0, tokens.Padding.Large),
				},
			}, {
				TopBarButton = React.createElement(IconButton, {
					icon = if props.shouldMountAsFullView then IconName.ChevronLargeLeft else IconName.X,
					variant = ButtonVariant.Utility,
					size = ButtonSize.Medium,
					isCircular = true,
					onActivated = if props.shouldMountAsFullView then props.onBack else props.onClose,
					testId = "--discovery-edp-iconbutton-bottomsheet-nav",
				}),
			}),
		}),
	})
end

return ExperienceDetailsBottomSheetTopBar