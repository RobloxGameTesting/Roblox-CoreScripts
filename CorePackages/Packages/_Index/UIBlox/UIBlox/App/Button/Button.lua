local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent3.Core

local React = require(parent4.React)
local Cryo = require(parent4.Cryo)
local RoactGamepad = require(parent4.RoactGamepad)
local t = require(parent4.t)
local Foundation = require(parent4.Foundation)
local FoundationButtonUtils = require(parent.FoundationButtonUtils)

local validateImage = require(core.ImageSet.Validator.validateImage)
local validateFontInfo = require(core.Style.Validator.validateFontInfo)
local validateTypographyInfo = require(parent3.Core.Style.Validator.validateTypographyInfo)

local ButtonType = require(parent.Enum.ButtonType)
local StandardButtonSize = require(core.Button.Enum.StandardButtonSize)
local GenericButton = require(core.Button.GenericButton)
local ControlState = require(core.Control.Enum.ControlState)

local isReactTagProp = require(parent3.Utility.isReactTagProp)

local Images = require(parent2.ImageSet.Images)
local CursorKind = require(parent2.SelectionImage.CursorKind)
local withSelectionCursorProvider = require(parent2.SelectionImage.withSelectionCursorProvider)
local useCursor = require(parent3.App.SelectionCursor.useCursor)
local UIBloxConfig = require(parent3.UIBloxConfig)

local Button = React.PureComponent:extend("Button")

local buttonStateColorMaps = {
	[ButtonType.Alert] = { [ControlState.Default] = "Alert" },
	[ButtonType.PrimaryContextual] = {
		[ControlState.Default] = "ContextualPrimaryDefault",
		[ControlState.Hover] = "ContextualPrimaryOnHover",
	},
	[ButtonType.PrimarySystem] = {
		[ControlState.Default] = "SystemPrimaryDefault",
		[ControlState.Hover] = "SystemPrimaryOnHover",
	},
	[ButtonType.Secondary] = {
		[ControlState.Default] = "SecondaryDefault",
		[ControlState.Hover] = "SecondaryOnHover",
	},
}

local contentStateColorMaps = {
	[ButtonType.Alert] = { [ControlState.Default] = "Alert" },
	[ButtonType.PrimaryContextual] = { [ControlState.Default] = "ContextualPrimaryContent" },
	[ButtonType.PrimarySystem] = { [ControlState.Default] = "SystemPrimaryContent" },
	[ButtonType.Secondary] = {
		[ControlState.Default] = "SecondaryContent",
		[ControlState.Hover] = "SecondaryOnHover",
	},
}

local buttonImages = {
	[ButtonType.Alert] = Images["component_assets/circle_17_stroke_1"],
	[ButtonType.PrimaryContextual] = Images["component_assets/circle_17"],
	[ButtonType.PrimarySystem] = Images["component_assets/circle_17"],
	[ButtonType.Secondary] = Images["component_assets/circle_17_stroke_1"],
}

local component_assetsbulletRight_s = {
	[ButtonType.PrimaryContextual] = Images["component_assets/bulletRight_17"],
	[ButtonType.PrimarySystem] = Images["component_assets/bulletRight_17"],
}

local byButtonType = {
	[ButtonType.Alert] = false,
	[ButtonType.PrimaryContextual] = true,
	[ButtonType.PrimarySystem] = false,
	[ButtonType.Secondary] = false,
}

local udim = UDim.new(0, 8)

Button.validateProps = t.strictInterface({
	[React.Tag] = isReactTagProp,
	buttonType = t.optional(ButtonType.isEnumValue),

	automaticSize = t.optional(t.EnumItem),

	size = t.optional(t.UDim2),

	standardSize = t.optional(StandardButtonSize.isEnumValue),

	maxWidth = t.optional(t.numberPositive),

	fitContent = t.optional(t.boolean),

	anchorPoint = t.optional(t.Vector2),

	position = t.optional(t.UDim2),

	layoutOrder = t.optional(t.number),

	icon = t.optional(validateImage),

	text = t.optional(t.string),

	inputIcon = t.optional(validateImage),

	fontStyle = t.optional(t.union(t.string, validateFontInfo, validateTypographyInfo)),

	buttonTextOverride = t.optional(t.table),

	isDisabled = t.optional(t.boolean),

	isLoading = t.optional(t.boolean),

	isHoverBackgroundEnabled = t.optional(t.boolean),

	isDelayedInput = t.optional(t.boolean),

	enableInputDelayed = t.optional(t.boolean),

	delayInputSeconds = t.optional(t.numberPositive),

	onActivated = t.callback,

	onStateChanged = t.optional(t.callback),

	userInteractionEnabled = t.optional(t.boolean),

	feedbackType = t.optional(t.string),

	Selectable = t.optional(t.boolean),
	NextSelectionDown = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	buttonRef = t.optional(t.union(t.table, t.callback)),

	isRoactGamepadEnabled = t.optional(t.boolean),

	cursor = t.optional(t.any),

	DO_NOT_USE_useUIBloxButton = t.optional(t.boolean),

	[React.Change.AbsoluteSize] = t.optional(t.callback),
	[React.Change.AbsolutePosition] = t.optional(t.callback),
})

Button.defaultProps = {
	buttonType = ButtonType.PrimarySystem,
	isDisabled = false,
	isLoading = false,
	isRoactGamepadEnabled = true,
}

function Button:render()
	return withSelectionCursorProvider(function(callback)
		local isRoactGamepadEnabled = self.props.isRoactGamepadEnabled
		return React.createElement(
			if isRoactGamepadEnabled then RoactGamepad.Focusable[GenericButton] else GenericButton,
			{
				[React.Tag] = self.props[React.Tag],
				Size = self.props.size,
				standardSize = self.props.standardSize,
				maxWidth = self.props.maxWidth,
				fitContent = self.props.fitContent,
				AnchorPoint = self.props.anchorPoint,
				Position = self.props.position,
				LayoutOrder = self.props.layoutOrder,
				SelectionImageObject =
					if self.props.cursor then self.props.cursor else callback(CursorKind.RoundedRectNoInset),
				icon = self.props.icon,
				text = self.props.text,
				inputIcon = self.props.inputIcon,
				fontStyle = self.props.fontStyle,
				isDisabled = self.props.isDisabled,
				isLoading = self.props.isLoading,

				isHoverBackgroundEnabled = byButtonType[self.props.buttonType],
				isDelayedInput = self.props.isDelayedInput,
				enableInputDelayed = self.props.enableInputDelayed,
				delayInputSeconds = self.props.delayInputSeconds,

				onActivated = self.props.onActivated,
				onStateChanged = self.props.onStateChanged,
				userInteractionEnabled = self.props.userInteractionEnabled,
				buttonImage = buttonImages[self.props.buttonType],
				delayedInputImage = component_assetsbulletRight_s[self.props.buttonType],
				buttonStateColorMap = buttonStateColorMaps[self.props.buttonType],
				contentStateColorMap = contentStateColorMaps[self.props.buttonType],
				buttonTextOverride = self.props.buttonTextOverride,

				Selectable = self.props.Selectable,
				NextSelectionUp = self.props.NextSelectionUp,
				NextSelectionDown = self.props.NextSelectionDown,
				NextSelectionLeft = self.props.NextSelectionLeft,
				NextSelectionRight = self.props.NextSelectionRight,
				ref = self.props.buttonRef,

				feedbackType = self.props.feedbackType,

				[React.Change.AbsoluteSize] = self.props[React.Change.AbsoluteSize],
				[React.Change.AbsolutePosition] = self.props[React.Change.AbsolutePosition],
			}
		)
	end)
end

local function fn(p)
	local cursor = useCursor(udim)
	local joined = Cryo.Dictionary.join({ cursor = cursor }, p)
	return React.createElement(Button, joined)
end

local forwardRef = React.forwardRef(function(p, p2)
	if UIBloxConfig.useFoundationButton and not p.DO_NOT_USE_useUIBloxButton then
		local tokens = Foundation.Hooks.useTokens()
		local joined = Cryo.Dictionary.join(Button.defaultProps, p)
		local isRoactGamepadEnabled = joined.isRoactGamepadEnabled

		local maxWidth = FoundationButtonUtils.getMaxWidth(joined.standardSize, joined.maxWidth)

		local ref = React.useRef(nil)
		local buttonRef = p.buttonRef or p2 or ref

		React.useLayoutEffect(function()
			local uiSizeConstraint
			if maxWidth and buttonRef and typeof(buttonRef) == "table" and buttonRef.current then
				uiSizeConstraint = Instance.new("UISizeConstraint")
				uiSizeConstraint.MaxSize = Vector2.new(maxWidth, math.huge)
				uiSizeConstraint.Parent = buttonRef.current
			end

			return function()
				if uiSizeConstraint then
					uiSizeConstraint.Parent = nil
					uiSizeConstraint:Destroy()
				end
			end
		end, { maxWidth, buttonRef })

		return React.createElement(
			if isRoactGamepadEnabled then RoactGamepad.Focusable[Foundation.Button] else Foundation.Button,
			{
				variant = FoundationButtonUtils.buttonMapping[joined.buttonType],
				size = FoundationButtonUtils.getSizeMapping(joined.standardSize, joined.size, tokens),
				width = FoundationButtonUtils.getWidth(joined.standardSize, joined.size, joined.fitContent),
				icon = FoundationButtonUtils.findIcon(joined.icon),
				text = joined.text,
				isLoading = joined.isLoading,
				isDisabled = joined.isDisabled
					or joined.userInteractionEnabled == false
					or joined.isDelayedInput and not joined.enableInputDelayed,
				inputDelay =
					if joined.isDelayedInput and joined.enableInputDelayed then joined.delayInputSeconds or 3 else nil,

				onActivated = joined.onActivated,
				testId = FoundationButtonUtils.getTestId(joined[React.Tag]),
				ref = buttonRef,
				AnchorPoint = joined.anchorPoint,
				Position = joined.position,
				LayoutOrder = joined.layoutOrder,

				onAbsoluteSizeChanged = joined[React.Change.AbsoluteSize],
				onAbsolutePositionChanged = joined[React.Change.AbsolutePosition],

				Selectable = joined.Selectable,
				NextSelectionUp = joined.NextSelectionUp,
				NextSelectionDown = joined.NextSelectionDown,
				NextSelectionLeft = joined.NextSelectionLeft,
				NextSelectionRight = joined.NextSelectionRight,
			}
		)
	end
	return React.createElement(
		fn,
		Cryo.Dictionary.join(p, {
			buttonRef = p.buttonRef or p2,
		})
	)
end)

forwardRef.validateProps = Button.validateProps

return forwardRef