local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)

local Images = require(parent4.App.ImageSet.Images)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local withStyle = require(parent4.Core.Style.withStyle)

local TileUnselectedOverlay = Roact.PureComponent:extend("TileUnselectedOverlay")

local squircleshollow = Images["squircles/hollow"]

TileUnselectedOverlay.validateProps = t.strictInterface({ ZIndex = t.optional(t.integer) })

function TileUnselectedOverlay:render()
	local zIndex = self.props.ZIndex

	return withStyle(function(p)
		local tokens = p.Tokens

		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			ZIndex = zIndex,
		}, {
			SelectionImage = Roact.createElement(ImageSetComponent.Label, {
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				Image = squircleshollow,
				Position = UDim2.new(1, -tokens.Size.Size_200, 0, tokens.Size.Size_200),
				Size = UDim2.fromOffset(24, 24),
			}),
		})
	end)
end

return TileUnselectedOverlay