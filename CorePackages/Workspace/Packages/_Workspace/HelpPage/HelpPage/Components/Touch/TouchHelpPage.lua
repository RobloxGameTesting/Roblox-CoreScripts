local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useKeybinds = require(Package.Hooks.useKeybinds)
local TouchControlsEnum = require(Package.Enums.TouchControlsEnum)
local TouchAction = require(Package.Components.Touch.TouchAction)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local Display = require(parent.Display)
local Constants = require(Package.Constants)
local userSettings = UserSettings()
local UserGameSettings = userSettings:GetService("UserGameSettings")
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation
local DeviceOrientationMode = RobloxAppEnums.DeviceOrientationMode

local defineFastFlag = game:DefineFastFlag("TouchHelpPageResponsiveUnits", false)

local function getTapOrRotate(tap, rotate, labels) -- 3 equivalent calls inferred from this helper
	assert(not (labels[tap] and labels[rotate]), "Cannot assign a position to both tap and rotate simultaneously.")

	if labels[tap] then
		return tap
	elseif labels[rotate] then
		return rotate
	end
	return nil
end

local memo = React.memo(function(p)
	local tokens = useTokens()
	local components = p.components
	local isPortrait = p.orientation == DeviceOrientationMode.Portrait

	local function createSideColumn(p: string, layoutOrder: number, topComponent, bottomComponent)
		return React.createElement(View, {
			tag = `align-x-{p} auto-x col flex-y-between size-0-full`,
			LayoutOrder = layoutOrder,
		}, {
			topComponent = topComponent,
			bottomComponent = bottomComponent,
		})
	end

	local sideColumn = createSideColumn(
		isPortrait and "center" or "left",
		1,
		components.topLeftComponent,
		components.bottomLeftComponent
	)
	local sideColumn2 = createSideColumn(
		isPortrait and "center" or "right",
		3,
		components.topRightComponent,
		components.bottomRightComponent
	)

	if isPortrait then
		return React.createElement(
			View,
			{ tag = "auto-y flex-x-between row size-full-0" },
			{
				Inner = React.createElement(
					View,
					{ tag = "col flex-y-fill padding-y-large padding-x-xxlarge size-full", LayoutOrder = 1 },
					{
						TopRow = React.createElement(
							View,
							{ tag = "auto-y size-full-0", LayoutOrder = 1 },
							{
								Columns = React.createElement(
									View,
									{ tag = "auto-y flex-x-between row size-full-0" },
									{
										LeftColumn = sideColumn,
										RightColumn = sideColumn2,
									}
								),
								Center = React.createElement(View, {
									tag = "auto-xy",
									AnchorPoint = Vector2.new(0.5, 0.5),
									Position = UDim2.fromScale(0.5, 0.5),
								}, { TopMid = components.topMidComponent }),
							}
						),
						BottomRow = React.createElement(
							View,
							{ tag = "auto-y size-full-0", LayoutOrder = 2 },
							{
								BottomMid = React.createElement(
									View,
									{
										tag = "align-x-center align-y-bottom auto-y padding-top-xxlarge row size-full-0",
										LayoutOrder = 4,
									},
									{ bottomMid = components.bottomMidComponent }
								),
							}
						),
					}
				),
			}
		)
	end
	return React.createElement(View, {
		tag = "auto-y flex-x-between row size-full-0",
		LayoutOrder = 1,
		padding = UDim2.fromOffset(tokens.Margin.Large, tokens.Margin.Small),
	}, {
		leftColumn = sideColumn,
		middleColumn = React.createElement(
			View,
			{ tag = "align-x-center auto-x col flex-y-fill size-0-full", LayoutOrder = 2 },
			{
				topMidContainer = React.createElement(
					View,
					{ tag = "align-y-center auto-x col size-0-full", LayoutOrder = 1 },
					{ topMid = components.topMidComponent }
				),
				bottomMidContainer = React.createElement(
					View,
					{ tag = "align-y-bottom auto-xy col", LayoutOrder = 2 },
					{ bottomMid = components.bottomMidComponent }
				),
			}
		),
		rightColumn = sideColumn2,
	})
end)

local function TouchHelpPage()
	local orientation = useDeviceOrientation()
	local controls = useKeybinds().controls
	local state, setState = React.useState(UserGameSettings.TouchMovementMode)
	local displayStore = Display.GetDisplayStore(false)
	local viewportSize = displayStore.getViewportSize(false)

	React.useEffect(function()
		local touchMovementModeChangedConnection = UserGameSettings:GetPropertyChangedSignal("TouchMovementMode")
			:Connect(function()
				setState(UserGameSettings.TouchMovementMode)
			end)

		return function()
			touchMovementModeChangedConnection:Disconnect()
		end
	end, {})

	local isClickToMove = state == Enum.TouchMovementMode.ClickToMove

	local labels = React.useMemo(function()
		local labels = {}

		if controls == nil then
			return labels
		end

		for _, control in controls do
			if control.touchInput ~= nil then
				local input
				if isClickToMove then
					input = control.touchInput.tapToMoveInput
				else
					input = control.touchInput.thumbstickInput
				end

				for _, key in ipairs(input) do
					assert(labels[key] == nil, "A touch input position cannot have multiple actions.")

					labels[key] = control.label
				end
			end
		end

		return labels
	end, { controls, state })

	if controls == nil then
		return nil
	end

	local tapOrRotate = getTapOrRotate(TouchControlsEnum.TopMidTap, TouchControlsEnum.TopMidRotate, labels) -- inferred equivalent call

	local tapOrRotate2 = getTapOrRotate(TouchControlsEnum.TopRightTap, TouchControlsEnum.TopRightRotate, labels) -- inferred equivalent call

	local tapOrRotate3 = getTapOrRotate(TouchControlsEnum.BottomLeftTap, TouchControlsEnum.BottomLeftRotate, labels) -- inferred equivalent call

	local components = {
		["topLeftComponent"] = labels[TouchControlsEnum.TopLeft] and React.createElement(TouchAction, {
			action = labels[TouchControlsEnum.TopLeft],
			touchInput = TouchControlsEnum.TopLeft,
			layoutOrder = 0,
		}) or React.createElement(View),

		bottomLeftComponent = tapOrRotate3 and React.createElement(TouchAction, {
			action = tapOrRotate3 and labels[tapOrRotate3],
			touchInput = tapOrRotate3,
			layoutOrder = 1,
		}) or React.createElement(View),

		topMidComponent = tapOrRotate and React.createElement(TouchAction, {
			action = tapOrRotate and labels[tapOrRotate],
			touchInput = tapOrRotate,
			layoutOrder = 1,
		}) or React.createElement(View),

		bottomMidComponent = labels[TouchControlsEnum.BottomMid] and React.createElement(TouchAction, {
			action = labels[TouchControlsEnum.BottomMid],
			touchInput = TouchControlsEnum.BottomMid,
			layoutOrder = 1,
		}) or React.createElement(View),

		topRightComponent = tapOrRotate2 and React.createElement(TouchAction, {
			action = tapOrRotate2 and labels[tapOrRotate2],
			touchInput = tapOrRotate2,
			layoutOrder = 1,
		}) or React.createElement(View),

		bottomRightComponent = labels[TouchControlsEnum.BottomRight] and React.createElement(TouchAction, {
			action = labels[TouchControlsEnum.BottomRight],
			touchInput = TouchControlsEnum.BottomRight,
			layoutOrder = 2,
		}) or React.createElement(View),
	}
	local pageComponent = React.createElement(memo, {
		components = components,
		orientation = orientation,
	})

	local screenOffset = Constants.HELP_PAGE.TOUCH_OFFSETS.BIG_SCREEN_OFFSET

	if
		viewportSize.X < Constants.HELP_PAGE.TOUCH_OFFSETS.SMALL_SCREEN_CUTOFF_X
		or viewportSize.Y < Constants.HELP_PAGE.TOUCH_OFFSETS.SMALL_SCREEN_CUTOFF_Y
	then
		screenOffset = Constants.HELP_PAGE.TOUCH_OFFSETS.SMALL_SCREEN_OFFSET
	end

	return React.createElement(View, {
		Size = if defineFastFlag then UDim2.fromScale(1, 1) else UDim2.new(1, 0, 0, viewportSize.Y - screenOffset),
		ClipsDescendants = true,
	}, { pageComponent = pageComponent })
end

return React.memo(TouchHelpPage)