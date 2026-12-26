local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Foundation = require(parent4.Foundation)
local Loading = Foundation.Loading
local IconSize = Foundation.Enums.IconSize

local LoadingStatePage = Roact.PureComponent:extend("LoadingStatePage")

function LoadingStatePage:render()
	return Roact.createElement(Loading, {
		size = IconSize.Medium,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	})
end

return LoadingStatePage