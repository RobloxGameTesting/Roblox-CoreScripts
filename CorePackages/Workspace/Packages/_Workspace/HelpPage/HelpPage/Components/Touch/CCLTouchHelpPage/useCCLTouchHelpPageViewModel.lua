local HelpPage = script:FindFirstAncestor("HelpPage")
local parent = HelpPage.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Display = require(parent.Display)
local SignalsReact = require(parent.SignalsReact)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local Constants = require(HelpPage.Constants)
local BindingConfigs = require(HelpPage.Configs.BindingConfigs)
local ConfigTypes = require(HelpPage.Configs.ConfigTypes)
local useKeybinds = require(HelpPage.Hooks.useKeybinds)
local TouchControlList = require(HelpPage.Components.Touch.TouchControlList)

local CCLTouchHelpPageView = require(script.Parent.CCLTouchHelpPageView)

local DeviceOrientationMode = RobloxAppEnums.DeviceOrientationMode

local function createMockLayout(tokens, smallButtonSize: number)
	local ratio = smallButtonSize / tokens.Size.Size_400
	local product = tokens.Size.Size_700 * ratio
	local x = product / 1.4142135623730951
	local x2 = smallButtonSize * 20
	local vector2 = Vector2.new(x2, x2 / (80 / 37))
	local inset = tokens.Gap.XSmall * ratio
	local vector = vector2 - Vector2.new(inset, inset)

	return {
		size = vector2,
		smallButtonSize = smallButtonSize,
		centerButtonSize = smallButtonSize * 1.625,
		inset = inset,
		cornerRadius = tokens.Radius.Large * ratio,
		centerButtonPosition = vector - Vector2.new(
			tokens.Padding.XLarge * ratio + smallButtonSize / 2 + x,
			tokens.Padding.Medium * ratio + smallButtonSize / 2 + x
		),
		slotOffsets = {
			Vector2.new(-x, -x),
			Vector2.new(-x, x),
			Vector2.new(x, -x),
			Vector2.new(-product, 0),
			Vector2.new(0, -product),
			Vector2.new(x, x),
		},
		topPadding = tokens.Padding.Medium * ratio,
		sidePadding = tokens.Padding.XLarge * ratio,
		topGap = tokens.Gap.XSmall * ratio,
	}
end

local function createAbilityControl(id: string, data)
	local disabled = data == nil or data.disabled == true
	return {
		id = id,
		label = if data then data.label else "InGame.HelpMenu.GenericAction",
		icon = Foundation.Enums.IconName.DiamondSimplified,
		assetId = if data then data.actionAssetId else nil,
		disabled = disabled,
	}
end

local function useCCLTouchHelpPageViewModel()
	local keybinds = useKeybinds()
	local tokens = Foundation.Hooks.useTokens()
	local deviceOrientation = RobloxAppHooks.useDeviceOrientation()
	local signalState = SignalsReact.useSignalState(Display.GetDisplayStore)
	local signalState2 = SignalsReact.useSignalState(signalState.getViewportSize)
	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)
	local state3, setState3 = React.useState(0)
	local onSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})
	local onLeftSizeChanged = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.Y)
	end, {})
	local onRightSizeChanged = React.useCallback(function(guiObject)
		setState3(guiObject.AbsoluteSize.Y)
	end, {})

	local controls = keybinds.controls or {}
	local leftControls = {}
	for _, v in ipairs({
		{ id = "UseTool", icon = Constants.HELP_PAGE.TOUCH_ICONS.TAP },
		{ id = "RotateCamera", icon = Constants.HELP_PAGE.TOUCH_ICONS.ROTATE },
		{ id = "ZoomInOut", icon = Constants.HELP_PAGE.TOUCH_ICONS.ZOOM },
		{ id = "Move", icon = Constants.HELP_PAGE.TOUCH_ICONS.ROTATE },
	}) do
		local control = controls[v.id] or BindingConfigs.Controls[v.id]
		if control then
			table.insert(leftControls, {
				id = v.id,
				label = control.label,
				icon = v.icon,
				disabled = control.disabled,
			})
		end
	end

	local abilityControl = createAbilityControl("AbilityAction1", controls.AbilityAction1)

	local slots = {}
	for i = 2, 7 do
		local text = "AbilityAction" .. i
		local control = controls[text]
		table.insert(slots, createAbilityControl(text, control))
	end
	local rightControls = { abilityControl }
	for _, slot in ipairs(slots) do
		table.insert(rightControls, slot)
	end
	table.insert(rightControls, {
		id = "MoreActions",
		label = "InGame.HelpMenu.GenericAction",
		icon = Foundation.Enums.IconName.DiamondSimplified,
	})

	local size_500 = tokens.Size.Size_500
	local mockLayout = createMockLayout(tokens, size_500)
	local flag = deviceOrientation == DeviceOrientationMode.Portrait
		and (
			signalState2.X < Constants.HELP_PAGE.TOUCH_OFFSETS.SMALL_SCREEN_CUTOFF_X
			or signalState2.Y < Constants.HELP_PAGE.TOUCH_OFFSETS.SMALL_SCREEN_CUTOFF_Y
		)

	local x = if flag then state else math.max(0, state * 0.5 - 2 * tokens.Gap.Large)
	local y = x / (80 / 37)
	local max = math.max(y, state2, state3)
	local yOffset = y + tokens.Gap.Large

	return {
		abilitiesAvailable = keybinds.abilitiesAvailable == true,
		leftControls = leftControls,
		rightControls = rightControls,
		centerControl = abilityControl,
		slots = slots,
		layout = {
			leftAnchor = if flag then Vector2.zero else Vector2.new(1, 0),
			leftPosition = if flag then UDim2.fromOffset(0, yOffset) else UDim2.new(0.25, 0, 0, (max - state2) / 2),
			rightAnchor = if flag then Vector2.new(1, 0) else Vector2.zero,
			rightPosition = if flag then UDim2.new(1, 0, 0, yOffset) else UDim2.new(0.75, 0, 0, (max - state3) / 2),
			columnWidth = if flag then 0.5 else 0.25,
			columnScale = 1,
			diagramSize = Vector2.new(x, y),
			diagramOffsetY = if flag then 0 else (max - y) / 2,
			topPadding = UDim.new(0, tokens.Padding.Small),
			bottomPadding = UDim.new(0, tokens.Padding.XXLarge),
		},
		onSizeChanged = onSizeChanged,
		onLeftSizeChanged = onLeftSizeChanged,
		onRightSizeChanged = onRightSizeChanged,
		mockLayout = mockLayout,
	}
end

return useCCLTouchHelpPageViewModel