local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local withStyle = require(parent4.Core.Style.withStyle)

local core = parent4.Core
local getIconSize = require(parent3.ImageSet.getIconSize)
local IconSize = require(parent3.ImageSet.Enum.IconSize)
local Interactable = require(core.Control.Interactable)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)

local ScrollButton = Roact.PureComponent:extend("ScrollButton")

ScrollButton.validateProps = t.strictInterface({
	icon = t.table,

	callback = t.callback,
})

function ScrollButton:render()
	return withStyle(function(p)
		return Roact.createElement(Interactable, {
			AutoButtonColor = false,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = p.Theme.BackgroundUIContrast.Color,
			BackgroundTransparency = p.Theme.BackgroundUIContrast.Transparency,
			BorderSizePixel = 0,
			[Roact.Event.Activated] = self.props.callback,

			onStateChanged = function() end,
		}, {
			Icon = Roact.createElement(ImageSetComponent.Label, {
				Size = UDim2.fromOffset(getIconSize(IconSize.Medium), getIconSize(IconSize.Medium)),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = self.props.icon,
				ImageColor3 = p.Theme.IconEmphasis.Color,
				ImageTransparency = p.Theme.IconEmphasis.Transparency,
			}),
		})
	end)
end

return ScrollButton