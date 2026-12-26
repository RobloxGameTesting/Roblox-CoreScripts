local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Types = require(script.Parent.Parent.Types)

local function useDetailsPageRenderItems(items, headerContainer, vector2: Vector2, vector2_2: Vector2)
	local result = React.useMemo(function()
		local result = {}
		for key, item in items do
			table.insert(result, {
				index = item.portraitLayoutOrder + 1,
				renderComponent = item.renderComponent,
				showCornerGradient = item.showCornerGradient,
				useSelectionBumper = item.useSelectionBumper,
				key = key,
			})
		end

		table.sort(result, function(a, b): boolean
			if not b.index then
				return true
			end
			if not a.index then
				return false
			end
			return a.index <= b.index
		end)

		return result
	end, { items })

	local clone = React.useMemo(function()
		local clone = table.clone(result)

		table.insert(clone, 1, {
			index = 1,
			key = "Header",
			showCornerGradient = true,
			renderComponent = function()
				return React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, vector2.Y - vector2_2.Y * 2),
					BackgroundTransparency = 1,
				}, {
					Layout = React.createElement("UIListLayout", {
						VerticalAlignment = Enum.VerticalAlignment.Bottom,
					}),
					HeaderContainer = headerContainer,
				})
			end,
		})
		return clone
	end, { result, headerContainer, vector2.Y, vector2_2.Y })

	return clone
end

return useDetailsPageRenderItems