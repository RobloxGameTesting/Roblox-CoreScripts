local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local parent6 = parent5.Parent

local Roact = require(parent6.Roact)
local Cryo = require(parent6.Cryo)
local t = require(parent6.t)
local Images = require(parent6.UIBlox.App.ImageSet.Images)

local GenericSelectionCell = require(parent6.UIBlox.Core.Cell.GenericSelectionCell)

local component_assetscircle_24_stroke_1 = Images["component_assets/circle_24_stroke_1"]
local component_assetscircle_16 = Images["component_assets/circle_16"]

local SmallRadioButtonCell = Roact.PureComponent:extend("SmallRadioButtonCell")

SmallRadioButtonCell.validateProps = t.strictInterface({
	id = t.string,

	text = t.optional(t.string),

	onActivated = t.optional(t.callback),

	isSelected = t.optional(t.boolean),

	isDisabled = t.optional(t.boolean),

	useDefaultControlState = t.optional(t.boolean),

	layoutOrder = t.optional(t.number),

	controlRef = t.optional(t.table),
	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	SelectionImageObject = t.optional(t.table),
})

SmallRadioButtonCell.defaultProps = {
	text = "",
	isSelected = false,
}

function SmallRadioButtonCell:init()
	function self.onSetValue()
		self.props.onActivated(self.props.id)
	end
end

function SmallRadioButtonCell:render()
	assert(self.validateProps(self.props))

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 56),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		LayoutOrder = self.props.layoutOrder,
	}, {
		GenericSelectionCell = Roact.createElement(GenericSelectionCell, {
			isSelected = self.props.isSelected,
			isDisabled = self.props.isDisabled,
			defaultImage = component_assetscircle_24_stroke_1,
			selectedImage = component_assetscircle_16,
			defaultImageSize = 24,
			selectedImageSize = 16,
			text = self.props.text,
			onActivated = self.onSetValue,
			useDefaultControlState = self.props.useDefaultControlState,

			[Roact.Ref] = self.props.controlRef,
			NextSelectionUp = self.props.NextSelectionUp,
			NextSelectionDown = self.props.NextSelectionDown,
			NextSelectionLeft = self.props.NextSelectionLeft,
			NextSelectionRight = self.props.NextSelectionRight,
			SelectionImageObject = self.props.SelectionImageObject,
		}),
	})
end

return Roact.forwardRef(function(p, controlRef)
	return Roact.createElement(SmallRadioButtonCell, Cryo.Dictionary.join(p, { controlRef = controlRef }))
end)