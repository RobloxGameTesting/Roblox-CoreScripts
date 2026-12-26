local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local SignalsReact = require(parent2.SignalsReact)

local GetThemeBackgroundStore = require(parent.Stores.GetThemeBackgroundStore)
local ThemeBackgroundImage = require(parent.ThemeBackgroundImage)
local ThemeBackgroundTypes = require(parent.ThemeBackgroundTypes)

local function ThemeBackgroundSlice(props)
	local signalBinding = SignalsReact.useSignalBinding(GetThemeBackgroundStore(false).getGeometry)
	local state, setState = React.useBinding(Vector2.zero)
	local ref = React.useCallback(function(guiObject)
		if guiObject then
			setState(guiObject.AbsolutePosition)
		end
	end, {})

	local position = React.useMemo(function()
		return React.joinBindings({ signalBinding, state }):map(function(list): UDim2
			local item = list[1]
			local item2 = list[2]
			local vector = item.position - item2
			return UDim2.fromOffset(vector.X, vector.Y)
		end)
	end, { signalBinding })

	local size = React.useMemo(function()
		return signalBinding:map(function(value)
			return UDim2.fromOffset(value.size.X, value.size.Y)
		end)
	end, { signalBinding })

	return React.createElement("Frame", {
		BackgroundColor3 = props.baseColor,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Size = UDim2.fromScale(1, 1),
		ZIndex = -1,
		ref = ref,
		[React.Change.AbsolutePosition] = ref,
	}, {
		Image = React.createElement(ThemeBackgroundImage, {
			image = props.image,
			Position = position,
			Size = size,
		}),
	})
end

return ThemeBackgroundSlice