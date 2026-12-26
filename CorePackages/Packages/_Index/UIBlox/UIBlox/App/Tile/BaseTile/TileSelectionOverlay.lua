local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local withStyle = require(parent4.Core.Style.withStyle)

local Images = require(parent4.App.ImageSet.Images)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)

local TileSelectionOverlay = Roact.PureComponent:extend("TileSelectionOverlay")

TileSelectionOverlay.validateProps = t.strictInterface({
	ZIndex = t.optional(t.integer),
	cornerRadius = t.optional(t.UDim),
})

TileSelectionOverlay.defaultProps = { cornerRadius = UDim.new(0, 0) }

function TileSelectionOverlay:render()
	local zIndex = self.props.ZIndex
	local cornerRadius = self.props.cornerRadius

	local iconsactionsselectOn = Images["icons/actions/selectOn"]
	local vector = iconsactionsselectOn.ImageRectSize / Images.ImagesResolutionScale

	return withStyle(function(p)
		local theme = p.Theme
		local tokens = p.Tokens

		return Roact.createElement("Frame", {
			BackgroundColor3 = theme.Overlay.Color,
			BackgroundTransparency = theme.Overlay.Transparency,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			ZIndex = zIndex,
		}, {
			SelectionImage = Roact.createElement(ImageSetComponent.Label, {
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				Image = iconsactionsselectOn,
				Position = UDim2.new(1, -tokens.Size.Size_50, 0, tokens.Size.Size_50),
				Size = UDim2.new(0, vector.X, 0, vector.Y),
			}),
			UICorner = cornerRadius ~= UDim.new(0, 0)
				and Roact.createElement("UICorner", { CornerRadius = cornerRadius })
				or nil,
		})
	end)
end

return TileSelectionOverlay