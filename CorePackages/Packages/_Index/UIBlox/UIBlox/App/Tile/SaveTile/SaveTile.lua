local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local Cryo = require(parent5.Cryo)
local t = require(parent5.t)

local Images = require(parent4.App.ImageSet.Images)
local Tile = require(parent2.BaseTile.Tile)

local SaveTile = Roact.PureComponent:extend("SaveTile")

SaveTile.validateProps = t.strictInterface({
	hasRoundedCorners = t.optional(t.boolean),

	onActivated = t.optional(t.callback),

	isDisabled = t.optional(t.boolean),

	thumbnail = t.optional(t.union(t.string, t.table)),

	thumbnailSize = t.optional(t.UDim2),

	thumbnailTransparency = t.optional(t.number),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	thumbnailRef = t.optional(t.table),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

SaveTile.defaultProps = {
	hasRoundedCorners = true,
	thumbnail = Images["icons/actions/edit/add"],
	thumbnailSize = UDim2.new(0, 36, 0, 36),
	thumbnailTransparency = 0,
	isRoactGamepadEnabled = true,
}

function SaveTile:render()
	local hasRoundedCorners = self.props.hasRoundedCorners
	local onActivated = self.props.onActivated
	local isDisabled = self.props.isDisabled
	local thumbnail = self.props.thumbnail
	local thumbnailSize = self.props.thumbnailSize
	local thumbnailTransparency = self.props.thumbnailTransparency

	return Roact.createElement(Tile, {
		hasRoundedCorners = hasRoundedCorners,
		name = "",
		onActivated = onActivated,
		isDisabled = isDisabled,
		thumbnail = thumbnail,
		thumbnailSize = thumbnailSize,
		thumbnailTransparency = thumbnailTransparency,
		isRoactGamepadEnabled = self.props.isRoactGamepadEnabled,
		NextSelectionLeft = self.props.NextSelectionLeft,
		NextSelectionRight = self.props.NextSelectionRight,
		NextSelectionUp = self.props.NextSelectionUp,
		NextSelectionDown = self.props.NextSelectionDown,
		[Roact.Ref] = self.props.thumbnailRef,
	})
end

return Roact.forwardRef(function(p, thumbnailRef)
	return Roact.createElement(
		SaveTile,
		Cryo.Dictionary.join(p, { thumbnailRef = thumbnailRef })
	)
end)