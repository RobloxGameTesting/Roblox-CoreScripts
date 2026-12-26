local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local TileShape = require(AvatarWorkshop.Constants.TileShape)

local function AddNewCard(props)
	return React.createElement(Foundation.View, {
		tag = "size-full",
		LayoutOrder = props.LayoutOrder,
	}, {
		Card = React.createElement(Foundation.View, {
			tag = "col gap-small size-full-0 auto-y",
			onActivated = props.onActivated,
			stateLayer = { affordance = StateLayerAffordance.None },
			testId = "avatar-workshop-add-new-card",
		}, {
			Thumbnail = React.createElement(Foundation.Image, {
				tag = "radius-medium clip bg-shift-200",
				Size = UDim2.new(1, 0, 0, TileShape.MAX_THUMBNAIL_HEIGHT),
				aspectRatio = {
					AspectRatio = if props.tileShape == "Tall" then TileShape.TALL_ASPECT else TileShape.SQUARE_ASPECT,
					AspectType = Enum.AspectType.FitWithinMaxSize,
					DominantAxis = Enum.DominantAxis.Width,
				},
				ScaleType = Enum.ScaleType.Crop,
				LayoutOrder = 1,
				Image = "",
			}),
		}),

		Icon = React.createElement(Foundation.Icon, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			name = IconName.PlusLarge,
			size = IconSize.Large,
			ZIndex = 2,
		}),
	})
end

return AddNewCard