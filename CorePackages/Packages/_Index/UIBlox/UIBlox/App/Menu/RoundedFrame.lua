local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local LuauPolyfill = require(parent4.LuauPolyfill)
local Object = LuauPolyfill.Object

local StyleTypes = require(parent2.Style.StyleTypes)

local v = { zIndex = 1 }

return function(p)
	local result = Object.assign({}, v, p)
	return React.createElement("Frame", {
		ZIndex = result.zIndex,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		TopContainer = React.createElement("Frame", {
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.fromScale(1, 0.5),
			ClipsDescendants = true,
			BackgroundTransparency = 1,
		}, {
			Content = React.createElement("Frame", {
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(1, 2),
				BackgroundColor3 = result.background.Color,
				BackgroundTransparency = result.background.Transparency,
			}, {
				UICorner = if result.topCornerRadius
					then React.createElement("UICorner", { CornerRadius = result.topCornerRadius })
					else nil,
			}),
		}),

		BottomContainer = React.createElement("Frame", {
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(1, 0.5),
			ClipsDescendants = true,
			BackgroundTransparency = 1,
		}, {
			Content = React.createElement("Frame", {
				Position = UDim2.fromScale(0, -1),
				Size = UDim2.fromScale(1, 2),
				BackgroundColor3 = result.background.Color,
				BackgroundTransparency = result.background.Transparency,
			}, {
				UICorner = if result.bottomCornerRadius
					then React.createElement("UICorner", {
						CornerRadius = result.bottomCornerRadius,
					})
					else nil,
			}),
		}),
	})
end