local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local ThemeBackgroundFill = require(parent.ThemeBackgroundFill)

local function ThemeBackgroundClippedFill(props)
	local clipRight = props.clipRight
	local overscan = props.overscan

	local state, setState = React.useBinding(0)
	local ref = React.useRef(nil)

	local callback = React.useCallback(function()
		local current = ref.current
		if current == nil then
			return
		end
		local value = state:getValue()
		local max = current.AbsoluteSize.X + value
		local x = math.clamp(current.AbsolutePosition.X + max - clipRight, 0, max)
		if x ~= value then
			setState(x)
		end
	end, { state, clipRight })

	local ref2 = React.useCallback(function(current)
		ref.current = current
		callback()
	end, { callback })

	React.useLayoutEffect(callback, { callback })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(-overscan, -overscan),
		Size = state:map(function(value: number)
			return UDim2.new(1, overscan * 2 - value, 1, overscan * 2)
		end),
		ZIndex = 0,
		ref = ref2,
		[React.Change.AbsolutePosition] = callback,
		[React.Change.AbsoluteSize] = callback,
	}, {
		ThemeBackground = React.createElement(ThemeBackgroundFill, {
			image = props.image,
			baseColor = props.baseColor,
			onPageChanged = props.onPageChanged,
			Size = state:map(function(xOffset: number)
				return UDim2.new(1, xOffset, 1, 0)
			end),
		}),
	})
end

return ThemeBackgroundClippedFill