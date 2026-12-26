local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)
local t = require(parent4.t)
local withStyle = require(parent3.Core.Style.withStyle)

local ControlState = require(parent4.UIBlox.Core.Control.Enum.ControlState)
local GenericCell = require(parent4.UIBlox.Core.Cell.GenericCell)
local ImageSetComponent = require(parent4.UIBlox.Core.ImageSet.ImageSetComponent)

local GenericSelectionCell = Roact.PureComponent:extend("GenericSelectionCell")

local v = {
	[ControlState.Default] = "BackgroundDefault",
	[ControlState.Hover] = "BackgroundOnHover",
	[ControlState.Pressed] = "BackgroundOnPress",
}

local v2 = {
	[ControlState.Default] = "IconDefault",
	[ControlState.Hover] = "IconEmphasis",
	[ControlState.Pressed] = "IconDefault",
}

local function getCellStyle(keys, key, p)
	local key2 = keys[key] or keys[ControlState.Default]

	local cellStyle = {
		Color = p.Theme[key2].Color,
		Transparency = p.Theme[key2].Transparency,
	}

	if key == ControlState.Default or key == ControlState.Disabled then
		cellStyle.Transparency = 1
	end

	return cellStyle
end

local function getIconStyle(keys, key, p)
	local key2 = keys[key] or keys[ControlState.Default]

	local iconStyle = {
		Color = p.Theme[key2].Color,
		Transparency = p.Theme[key2].Transparency,
	}

	if key == ControlState.Disabled or key == ControlState.Pressed then
		iconStyle.Transparency = 0.5 * iconStyle.Transparency + 0.5
	end

	return iconStyle
end

local function getTextStyle(p, p2) -- 2 equivalent calls inferred from this helper
	local textStyle = {
		Color = p.Color,
		Transparency = p.Transparency,
	}

	if p2 == ControlState.Disabled or p2 == ControlState.Pressed then
		textStyle.Transparency = 0.5 * textStyle.Transparency + 0.5
	end

	return textStyle
end

GenericSelectionCell.validateProps = t.strictInterface({
	text = t.string,

	subtitleText = t.optional(t.string),

	defaultImage = t.union(t.string, t.table),

	selectedImage = t.union(t.string, t.table),

	defaultImageSize = t.number,

	selectedImageSize = t.number,

	onActivated = t.optional(t.callback),

	isSelected = t.optional(t.boolean),

	isDisabled = t.optional(t.boolean),

	useDefaultControlState = t.optional(t.boolean),

	controlRef = t.optional(t.table),
	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	SelectionImageObject = t.optional(t.table),
})

GenericSelectionCell.defaultProps = { isSelected = false }

function GenericSelectionCell:init()
	self.state = { controlState = ControlState.Default }

	function self.onStateChanged(_, controlState)
		self:setState({ controlState = controlState })
	end
end

function GenericSelectionCell:render()
	assert(self.validateProps(self.props))

	return withStyle(function(p)
		local font = p.Font
		local theme = p.Theme

		local v3 = self.props.useDefaultControlState and ControlState.Default or self.state.controlState

		local iconStyle = getIconStyle(v2, v3, p)
		local cellStyle = getCellStyle(v, v3, p)
		local textStyle = getTextStyle(theme.TextEmphasis, v3) -- inferred equivalent call
		local textStyle2 = getTextStyle(theme.TextDefault, v3) -- inferred equivalent call
		local divider = theme.Divider

		return Roact.createElement(GenericCell, {
			titleText = self.props.text,
			colorStyle = cellStyle,
			textStyle = textStyle,
			fontStyle = font.Header2,
			subtitleText = self.props.subtitleText,
			subtitleTextStyle = textStyle2,
			subtitleFontStyle = font.Body,
			rightContentWidth = self.props.defaultImageSize,
			onActivated = self.props.onActivated,
			dividerStyle = divider,
			isDisabled = self.props.isDisabled,
			[Roact.Ref] = self.props.controlRef,
			NextSelectionUp = self.props.NextSelectionUp,
			NextSelectionDown = self.props.NextSelectionDown,
			NextSelectionLeft = self.props.NextSelectionLeft,
			NextSelectionRight = self.props.NextSelectionRight,
			SelectionImageObject = self.props.SelectionImageObject,
			renderRightContent = function()
				return Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(0, self.props.defaultImageSize, 1, 0),
					LayoutOrder = 3,
				}, {
					SelectionImage = Roact.createElement(ImageSetComponent.Label, {
						BackgroundTransparency = 1,
						Image = self.props.defaultImage,
						Size = UDim2.new(0, self.props.defaultImageSize, 0, self.props.defaultImageSize),
						ImageColor3 = iconStyle.Color,
						ImageTransparency = iconStyle.Transparency,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
					}, {
						SelectedImage = self.props.isSelected and Roact.createElement(ImageSetComponent.Label, {
							BackgroundTransparency = 1,
							Image = self.props.selectedImage,
							Size = UDim2.new(0, self.props.selectedImageSize, 0, self.props.selectedImageSize),
							ImageColor3 = iconStyle.Color,
							ImageTransparency = iconStyle.Transparency,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),
						}),
					}),
				})
			end,
			onStateChanged = self.onStateChanged,
		})
	end)
end

return Roact.forwardRef(function(p, controlRef)
	return Roact.createElement(
		GenericSelectionCell,
		Cryo.Dictionary.join(p, { controlRef = controlRef })
	)
end)