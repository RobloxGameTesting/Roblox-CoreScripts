local Package = script.Parent.Parent.Parent.Parent

local Roact = require(Package.Roact)
local t = require(Package.t)
local Cryo = require(Package.Cryo)
local withStyle = require(Package.UIBlox.Core.Style.withStyle)
local Images = require(Package.UIBlox.App.ImageSet.Images)
local InputButton = require(Package.UIBlox.Core.InputButton.InputButton)
local RoactGamepad = require(Package.RoactGamepad)

local RadioButton = Roact.PureComponent:extend("RadioButton")

RadioButton.validateProps = t.strictInterface({
	text = t.string,
	isSelected = t.optional(t.boolean),

	isDisabled = t.optional(t.boolean),

	onActivated = t.callback,

	size = t.UDim2,

	layoutOrder = t.optional(t.number),
	id = t.number,

	NextSelectionDown = t.optional(t.table),

	NextSelectionUp = t.optional(t.table),

	NextSelectionLeft = t.optional(t.table),

	NextSelectionRight = t.optional(t.table),
	SelectionImageObject = t.optional(t.table),

	isRoactGamepadEnabled = t.optional(t.boolean),
	forwardRef = t.optional(t.table),
})

RadioButton.defaultProps = {
	text = "RadioButton Text",
	isSelected = false,
	isDisabled = false,
	layoutOrder = 0,
	isRoactGamepadEnabled = true,
}

function RadioButton:init()
	function self.onSetValue()
		if not self.props.isDisabled then
			self.props.onActivated(self.props.id)
		end
	end
end

function RadioButton:render()
	return withStyle(function(p)
		local theme = p.Theme

		local component_assetscircle_24_stroke_1 = Images["component_assets/circle_24_stroke_1"]
		local color = theme.TextDefault.Color

		local component_assetscircle_16 = Images["component_assets/circle_16"]
		local color2 = theme.TextDefault.Color

		local isSelected = self.props.isSelected

		local textDefaultColor = theme.TextDefault.Color
		local transparency = theme.TextDefault.Transparency

		if self.props.isDisabled then
			transparency = 0.5
		end
		local udim

		if isSelected then
			udim = UDim2.new(0, 18, 0, 18)
			color2 = theme.SystemPrimaryDefault.Color
			color = theme.SystemPrimaryDefault.Color
		else
			udim = UDim2.new(0, 0, 0, 0)
		end

		local inputButton
		if self.props.isRoactGamepadEnabled then
			inputButton = RoactGamepad.Focusable[InputButton]
		else
			inputButton = InputButton
		end

		return Roact.createElement(inputButton, {
			text = self.props.text,
			onActivated = self.onSetValue,
			size = self.props.size,
			image = component_assetscircle_24_stroke_1,
			imageColor = color,
			fillImage = component_assetscircle_16,
			fillImageSize = udim,
			fillImageColor = color2,
			selectedColor = theme.SystemPrimaryDefault.Color,
			textColor = textDefaultColor,
			transparency = transparency,
			layoutOrder = self.props.layoutOrder,
			isDisabled = self.props.isDisabled,
			isRoactGamepadEnabled = self.props.isRoactGamepadEnabled,
			[Roact.Ref] = self.props.forwardRef,
			NextSelectionUp = self.props.NextSelectionUp,
			NextSelectionDown = self.props.NextSelectionDown,
			NextSelectionLeft = self.props.NextSelectionLeft,
			NextSelectionRight = self.props.NextSelectionRight,
			SelectionImageObject = self.props.SelectionImageObject,
		})
	end)
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(RadioButton, Cryo.Dictionary.join(p, { forwardRef = forwardRef }))
end)