local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent3.Core

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Cryo = require(parent4.Cryo)
local Foundation = require(parent4.Foundation)

local Interactable = require(core.Control.Interactable)

local ControlState = require(core.Control.Enum.ControlState)

local withStyle = require(core.Style.withStyle)
local useStyle = require(parent3.Core.Style.useStyle)
local withSelectionCursorProvider = require(parent2.SelectionImage.withSelectionCursorProvider)
local useCursorByType = require(parent2.SelectionCursor.useCursorByType)
local CursorType = require(parent2.SelectionCursor.CursorType)
local CursorKind = require(parent2.SelectionImage.CursorKind)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local Skeleton = Foundation.Skeleton
local IconSize = require(parent2.Constant.IconSize)
local GenericTextLabel = require(core.Text.GenericTextLabel.GenericTextLabel)

local validateImage = require(core.ImageSet.Validator.validateImage)
local getContentStyle = require(core.Button.getContentStyle)
local validateTypographyInfo = require(core.Style.Validator.validateTypographyInfo)
local validateColorInfo = require(core.Style.Validator.validateColorInfo)

local StyleDefaults = require(script.Parent.StyleDefaults)

local DropdownMenuCell = Roact.PureComponent:extend("DropdownMenuCell")

local function getColorFromMap(dict, key)
	local v = dict[key] or dict[ControlState.Default]
	return {
		Color = v.Color,
		Transparency = v.Transparency,
	}
end

local function getButtonStyle(callback, buttonStateColorMap, controlState, p, isActivated) -- 1 equivalent call inferred from this helper
	local buttonStyle = callback(buttonStateColorMap, controlState, p)
	if controlState ~= ControlState.Disabled and controlState ~= ControlState.Pressed and isActivated then
		buttonStyle.Transparency = 0.5 * buttonStyle.Transparency + 0.5
	end
	return buttonStyle
end

local function getButtonContentStyle(callback, stateColorMap, controlState, p, isActivated, hasContent) -- 2 equivalent calls inferred from this helper
	local buttonContentStyle = callback(stateColorMap, controlState, p)

	if
		controlState ~= ControlState.Disabled
		and controlState ~= ControlState.Pressed
		and (isActivated or not hasContent)
	then
		buttonContentStyle.Transparency = 0.5 * buttonContentStyle.Transparency + 0.5
	end

	return buttonContentStyle
end

function DropdownMenuCell:init()
	self:setState({ controlState = ControlState.Initialize })

	function self.onStateChanged(p, controlState)
		self:setState({ controlState = controlState })
		if self.props.onStateChanged then
			self.props.onStateChanged(p, controlState)
		end
	end
end

local union = t.union(
	t.interface({ [ControlState.Default] = t.string }),
	t.interface({ [ControlState.Default] = validateColorInfo })
)

DropdownMenuCell.validateProps = t.interface({
	icon = t.optional(validateImage),

	text = t.optional(t.string),

	textFont = t.optional(validateTypographyInfo),

	buttonImage = validateImage,
	buttonStateColorMap = union,
	contentStateColorMap = union,
	textStateColorMap = t.optional(union),

	iconStateColorMap = t.optional(union),

	isDisabled = t.optional(t.boolean),

	isActivated = t.optional(t.boolean),

	hasContent = t.optional(t.boolean),

	isLoading = t.optional(t.boolean),

	onActivated = t.callback,

	onStateChanged = t.optional(t.callback),

	userInteractionEnabled = t.optional(t.boolean),

	iconSize = t.optional(t.number),

	containerPadding = t.optional(t.strictInterface({
		left = t.number,
		right = t.number,
	})),

	iconTextSpacing = t.optional(t.number),

	border = t.optional(t.strictInterface({
		cornerRadius = t.number,

		size = t.number,
	})),

	enableTokenOverride = t.optional(t.boolean),

	selectionOrder = t.optional(t.number),

	selectionCursor = t.optional(t.any),
})

DropdownMenuCell.defaultProps = {
	isDisabled = false,
	isLoading = false,
	SliceCenter = Rect.new(8, 8, 9, 9),
	iconSize = IconSize.Regular,
	containerPadding = { left = 12, right = 20 },
	iconTextSpacing = 5,

	border = { cornerRadius = 8, size = 1 },
	enableTokenOverride = false,
}

function DropdownMenuCell:render()
	return withStyle(function(value)
		return withSelectionCursorProvider(function(callback)
			assert(t.table(value), "Style provider is missing.")

			local controlState = self.state.controlState

			local text = self.props.text
			local icon = self.props.icon
			local iconSize = self.props.iconSize
			local containerPadding = self.props.containerPadding
			local iconTextSpacing = self.props.iconTextSpacing
			local isLoading = self.props.isLoading
			local isDisabled = self.props.isDisabled

			local buttonStateColorMap = self.props.buttonStateColorMap
			local contentStateColorMap = self.props.contentStateColorMap
			local textStateColorMap = self.props.textStateColorMap or contentStateColorMap
			local iconStateColorMap = self.props.iconStateColorMap or contentStateColorMap

			if isLoading then
				isDisabled = true
			end

			local selectionCursor = self.props.selectionCursor or callback and callback(CursorKind.RoundedRectNoInset)

			local callback2 = if self.props.enableTokenOverride then getColorFromMap else getContentStyle

			local buttonStyle = getButtonStyle( -- inferred equivalent call
				callback2,
				buttonStateColorMap,
				controlState,
				value,
				self.props.isActivated
			)

			local buttonContentStyle = text
				and getButtonContentStyle( -- inferred equivalent call
					callback2, textStateColorMap, controlState, value, self.props.isActivated, self.props.hasContent
				)

			local buttonContentStyle2 = icon
				and getButtonContentStyle( -- inferred equivalent call
					callback2, iconStateColorMap, controlState, value, self.props.isActivated, true
				)

			local buttonImage = self.props.buttonImage

			local fontStyle
			if self.props.enableTokenOverride then
				fontStyle = self.props.textFont
			else
				fontStyle = value.Font.Header2
			end

			local v
			if icon ~= nil then
				v = iconSize + iconTextSpacing + containerPadding.right
			else
				v = containerPadding.right
			end

			local v2

			if isLoading then
				v2 = {
					isLoadingShimmer = Roact.createElement(Skeleton, {
						Size = UDim2.fromScale(1, 1),
					}),
				}
			else
				local v3 = self.props[Roact.Children] or {
					TextContainer = Roact.createElement("Frame", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
					}, {
						UIListLayout = Roact.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							HorizontalAlignment = Enum.HorizontalAlignment.Left,
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						Padding = Roact.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, containerPadding.left),
						}),
						Text = if text
							then Roact.createElement(GenericTextLabel, {
								BackgroundTransparency = 1,
								Text = text,
								fontStyle = fontStyle,
								colorStyle = buttonContentStyle,
								LayoutOrder = 1,
								Size = UDim2.new(1, -v, 1, 0),
								TextTruncate = Enum.TextTruncate.AtEnd,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextWrapped = false,
							})
							else nil,
					}),

					IconContainer = Roact.createElement(
						"Frame",
						{
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
						},
						{
							UIListLayout = Roact.createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Horizontal,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								HorizontalAlignment = Enum.HorizontalAlignment.Right,
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),
							Padding = Roact.createElement("UIPadding", {
								PaddingRight = UDim.new(0, containerPadding.right),
							}),
							Icon = icon and Roact.createElement(ImageSetComponent.Label, {
								Size = UDim2.fromOffset(iconSize, iconSize),
								BackgroundTransparency = 1,
								Image = icon,
								ImageColor3 = buttonContentStyle2.Color,
								ImageTransparency = buttonContentStyle2.Transparency,
								LayoutOrder = 2,
							}) or nil,
						}
					),
				}
				v2 = v3
			end

			local v3 = {
				isActivated = Cryo.None,
				hasContent = Cryo.None,
				icon = Cryo.None,
				text = Cryo.None,
				textFont = Cryo.None,
				buttonImage = Cryo.None,
				buttonStateColorMap = Cryo.None,
				contentStateColorMap = Cryo.None,
				textStateColorMap = Cryo.None,
				iconStateColorMap = Cryo.None,
				iconSize = Cryo.None,
				containerPadding = Cryo.None,
				iconTextSpacing = Cryo.None,
				border = Cryo.None,
				enableTokenOverride = Cryo.None,
				onActivated = Cryo.None,
				isLoading = Cryo.None,
				[Roact.Children] = Cryo.None,
				isDisabled = isDisabled,
				onStateChanged = self.onStateChanged,
				userInteractionEnabled = self.props.userInteractionEnabled,
				ScaleType = Enum.ScaleType.Slice,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				selectionCursor = Cryo.None,
				SelectionImageObject = selectionCursor,
				SelectionOrder = self.props.selectionOrder,
				[Roact.Event.Activated] = self.props.onActivated,
			}

			local joined, v4, udim

			if self.props.enableTokenOverride then
				local size = self.props.border.size
				udim = UDim2.new(1, -2 * size, 1, -2 * size)
				v4 = {
					UIStroke = Roact.createElement("UIStroke", {
						Color = buttonStyle.Color,
						Transparency = buttonStyle.Transparency,
						Thickness = size,
					}),
					UICorner = Roact.createElement("UICorner", {
						CornerRadius = UDim.new(0, self.props.border.cornerRadius),
					}),
				}
				joined = Cryo.Dictionary.join(self.props, v3)
			else
				udim = UDim2.new(1, 0, 1, 0)
				v4 = {}
				joined = Cryo.Dictionary.join(self.props, {
					Image = buttonImage,
					ImageColor3 = buttonStyle.Color,
					ImageTransparency = buttonStyle.Transparency,
				}, v3)
			end

			return Roact.createElement(Interactable, joined, {
				ButtonContent = Roact.createElement("Frame", {
					Size = udim,
					BackgroundTransparency = 1,
				}, Cryo.Dictionary.join(v4, v2)),
			})
		end)
	end)
end

return function(p)
	local selectionCursor = useCursorByType(CursorType.RoundedRectNoInset)
	local joined = Cryo.Dictionary.join(p, { selectionCursor = selectionCursor })
	if p.enableTokenOverride then
		local style = useStyle()
		joined = Cryo.Dictionary.join(StyleDefaults.getDropdownMenuCellDefaultTokens(style), p)
	end
	return Roact.createElement(DropdownMenuCell, joined)
end