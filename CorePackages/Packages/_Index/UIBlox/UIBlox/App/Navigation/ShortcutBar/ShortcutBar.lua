local UserInputService = game:GetService("UserInputService")

local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local UIBloxConfig = require(parent3.UIBloxConfig)

local React = require(parent4.React)
local ReactOtter = require(parent4.ReactOtter)
local Foundation = require(parent4.Foundation)

local ReactUtils = require(parent4.ReactUtils)
local useDelayedActionHandler = ReactUtils.useDelayedActionHandler
local useEventConnection = ReactUtils.useEventConnection

local LuauPolyfill = require(parent4.LuauPolyfill)
local Object = LuauPolyfill.Object
local useStyle = require(parent3.Core.Style.useStyle)

local Types = require(script.Parent.Types)
local Shortcut = require(script.Parent.Shortcut)

local useInputType = require(parent3.Utility.useInputType)
local Utilities = require(parent.Utilities)
local InputType = require(parent3.Enums.InputType)

local options = {
	dampingRatio = 2,
	frequency = 3,
}

local options2 = {
	items = {},
	spacingTop = 12,
	spacingTrailing = 30,
	spacingBottom = 12,
	spacingLeading = 18,
	itemsGap = 24,
	itemIconLabelGap = 6,
	actionTextSpacingLeading = 12,
}

local function ShortcutBar(props)
	local result = Object.assign({}, options2, props)
	local style = useStyle()

	local tokens = Foundation.Hooks.useTokens()

	local spacingTop, spacingTrailing, spacingBottom, spacingLeading, itemsGap, itemIconLabelGap
	local actionTextSpacingLeading
	if UIBloxConfig.useTokenizedShortcutBar then
		spacingTop = props.spacingTop or tokens.Padding.Small
		spacingTrailing = props.spacingTrailing or tokens.Padding.XLarge
		spacingBottom = props.spacingBottom or tokens.Padding.Small
		spacingLeading = props.spacingLeading or tokens.Padding.Medium
		itemsGap = props.itemsGap or tokens.Gap.Large
		itemIconLabelGap = props.itemIconLabelGap or tokens.Gap.XSmall
		actionTextSpacingLeading = props.actionTextSpacingLeading or tokens.Padding.Small
	end

	local children = {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, spacingTop or result.spacingTop),
			PaddingRight = UDim.new(0, spacingTrailing or result.spacingTrailing),
			PaddingBottom = UDim.new(0, spacingBottom or result.spacingBottom),
			PaddingLeft = UDim.new(0, spacingLeading or result.spacingLeading),
		}),
		ListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, itemsGap or result.itemsGap),
		}),
	}

	local inputType = useInputType()

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)

	local delayedActionHandler = useDelayedActionHandler(
		if result.transitionDelaySeconds then result.transitionDelaySeconds else 0,
		0.1,
		function()
			fn(ReactOtter.spring(0, options))
		end
	)

	local function onInputChanged()
		if result.transitionDelaySeconds then
			fn(ReactOtter.spring(1, options))
			delayedActionHandler()
		end
	end

	local state, setState = React.useState(Utilities.filterItems(result.items, inputType))

	useEventConnection(UserInputService.InputChanged, onInputChanged)
	React.useEffect(function()
		setState(Utilities.filterItems(result.items, inputType))
	end, {
		inputType,
		result.items,
	})

	for index, publicProps in ipairs(state) do
		children["Item" .. tostring(index)] = React.createElement(Shortcut, {
			index = index,
			iconLabelGap = itemIconLabelGap or result.itemIconLabelGap,
			actionTextSpacingLeading = actionTextSpacingLeading or result.actionTextSpacingLeading,
			publicProps = publicProps,
		})
	end

	if #state > 0 then
		local overMedia_0 = style.Tokens.Color.OverMedia.OverMedia_0
		return React.createElement("CanvasGroup", {
			Position = result.position,
			AnchorPoint = result.anchorPoint,
			BackgroundTransparency = 1,
			GroupTransparency = if result.transitionDelaySeconds then animatedBinding else 0,
			AutomaticSize = Enum.AutomaticSize.XY,
		}, {
			ShortcutBarComponent = React.createElement("Frame", {
				Size = UDim2.fromOffset(0, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = overMedia_0.Color3,
				BackgroundTransparency = overMedia_0.Transparency,
				AutomaticSize = Enum.AutomaticSize.XY,
			}, children),
		})
	end
	return nil
end

return ShortcutBar