local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local Image = require(Foundation.Components.Image)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local BrickColorConstants = require(Foundation.Components.ColorPicker.BrickColorConstants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local Wrappers = require(Foundation.Utility.Wrappers)
local Connection = Wrappers.Connection
local Signal = Wrappers.Signal

local function calculateGridRadius(len: number): number
	for i = 3, 20, 2 do
		local difference = i * i - math.floor(i / 2) * (math.floor(i / 2) + 1)
		if difference > len then
			return i - 2
		end
	end
	return 7
end

local function BottomRowSwatches(props)
	local state, setState = React.useState(0)
	local ref = React.useRef(nil)

	React.useEffect(function()
		local current = ref.current
		if not current then
			return
		end
		local x = math.round(current.AbsoluteSize.X)
		if x ~= state then
			setState(x)
		end
		local result = Signal.Connect(current:GetPropertyChangedSignal("AbsoluteSize"), function()
			setState(math.round(current.AbsoluteSize.X))
		end)
		return function()
			Connection.Disconnect(result)
		end
	end, { state })

	local children = {}
	if state > 0 then
		local len = #props.colors

		local difference = state - props.paddingHorizontal * 2
		local rounded = math.floor(difference / len)
		local product = rounded * (len - 1)
		local sum = props.paddingHorizontal + math.floor((difference - product) / 2)

		for i, color in ipairs(props.colors) do
			local xOffset = sum + rounded * (i - 1)

			children[`Swatch_{i}`] = React.createElement(Image, {
				Size = UDim2.fromOffset(props.swatchWidth, props.swatchHeight),
				Position = UDim2.fromOffset(xOffset, props.swatchCenterY),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Image = "component_assets/hexagon_24",
				imageStyle = { Color3 = color.Color },
			})
		end
	end

	return React.createElement(
		View,
		{
			tag = "size-full",
			ref = ref,
		},
		children
	)
end

local function BrickColorPicker(props)
	local tokens = useTokens()

	local size_200 = tokens.Size.Size_200
	local size_350 = tokens.Size.Size_350
	local size_400 = tokens.Size.Size_400
	local size_100 = tokens.Size.Size_100
	local size_350_2 = tokens.Size.Size_350
	local size_400_2 = tokens.Size.Size_400
	local size_200_2 = tokens.Size.Size_200

	local main = React.useMemo(function()
		return BrickColorConstants.MAIN
	end, {})

	local bottom = React.useMemo(function()
		return BrickColorConstants.BOTTOM
	end, {})

	local result = React.useMemo(function()
		local gridRadius = calculateGridRadius(#main)
		if gridRadius < 3 then
			warn("BrickColorPicker: Calculated grid radius is too small, falling back to minimum")
			return 3
		end
		return gridRadius
	end, {})

	local vectors, v = React.useMemo(
		function()
			local result2 = {}

			local index = 1

			local v = size_200 + 1
			local size_200_3 = size_200
			local rounded = math.round(v * 1.5)

			for i = 0, result - 1 do
				for j = 0, 2 * result - 1 - 1 do
					local difference = math.abs(math.floor(result / 2) - i)
					local difference2 = math.abs(math.floor((2 * result - 1) / 2) - j)

					if result > difference + difference2 and i % 2 == j % 2 and index <= #main then
						local x = size_200_3 * j
						local y = if rounded then rounded * i else math.round(v * 1.5 * i)

						table.insert(result2, {
							brickColor = main[index],
							x = x,
							y = y,
						})
						index += 1
					end
				end
			end

			local minX, maxX = math.huge, -math.huge
			local minY, maxY = math.huge, -math.huge

			for _, vector in result2 do
				minX = math.min(minX, vector.x - size_350 / 2)
				maxX = math.max(maxX, vector.x + size_350 / 2)
				minY = math.min(minY, vector.y - size_400 / 2)
				maxY = math.max(maxY, vector.y + size_400 / 2)
			end

			local v2 = {
				width = maxX - minX,
				height = maxY - minY,
				offset = Vector2.new(minX, minY),
			}

			return result2, v2
		end,
		{ result, size_200, main, bottom, tokens.Size.Size_100, tokens.Size.Size_50 }
	)

	local onActivated = React.useCallback(function(guiObject, input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local foundVector
			local minValue = math.huge
			local dx = input.Position.X - guiObject.AbsolutePosition.X
			local dy = input.Position.Y - guiObject.AbsolutePosition.Y
			local x = dx + v.offset.X
			local y = dy + v.offset.Y

			for _, vector in vectors do
				local sum = (x - vector.x) ^ 2 + (y - vector.y) ^ 2
				if sum < minValue then
					minValue = sum
					foundVector = vector
				end
			end

			if foundVector and minValue < size_200 * size_200 then
				props.onBrickColorChanged(foundVector.brickColor)
				if props.onColorChanged then
					props.onColorChanged(foundVector.brickColor.Color)
				end
			end
		end
	end, { vectors, v, size_200, props.onBrickColorChanged, props.onColorChanged })

	local onActivated2 = React.useCallback(function(guiObject, input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local dx = input.Position.X - guiObject.AbsolutePosition.X
			local x = guiObject.AbsoluteSize.X
			local difference = x - 2 * size_100
			local difference2 = dx - size_100

			if difference2 >= 0 and difference2 <= difference then
				local clamped = math.clamp(math.floor(difference2 / difference * #bottom) + 1, 1, #bottom)
				local entry = bottom[clamped]
				props.onBrickColorChanged(entry)
				if props.onColorChanged then
					props.onColorChanged(entry.Color)
				end
			end
		end
	end, { bottom, props.onBrickColorChanged, props.onColorChanged })

	local callback = React.useCallback(
		function(props, flag: boolean)
			local udim = UDim2.fromOffset(props.x - v.offset.X, props.y - v.offset.Y)

			local v2 = {}

			if flag then
				v2.outline = React.createElement(Image, {
					Size = UDim2.fromOffset(
						size_350 + size_200_2,
						size_400 + size_200_2
					),
					Position = udim,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Image = "component_assets/hexagon_24",
					imageStyle = tokens.Color.System.Emphasis,
					ZIndex = 1,
				})
			end

			v2.hexagon = React.createElement(Image, {
				Size = UDim2.fromOffset(size_350, size_400),
				Position = udim,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Image = "component_assets/hexagon_24",
				imageStyle = { Color3 = props.brickColor.Color },
				ZIndex = 2,
			})

			return v2
		end,
		{
			v.offset.X,
			v.offset.Y,
			size_350,
			size_400,
			tokens,
		}
	)

	local callback2 = React.useCallback(function()
		local result = {}
		local value = props.selectedColor and props.selectedColor:getValue() or nil

		for k, vector in vectors do
			local result2 = callback(vector, value ~= nil and value == vector.brickColor.Color)

			for k2, v in result2 do
				result[`{k2}_{k}`] = v
			end
		end

		return result
	end, { props.selectedColor })

	return React.createElement(
		View,
		withCommonProps(props, { tag = "col align-x-center gap-small size-full-0 auto-y" }),
		{
			ColorGrid = React.createElement(View, {
				Size = UDim2.fromOffset(v.width, v.height),
				LayoutOrder = 1,
				onActivated = onActivated,
				stateLayer = { affordance = StateLayerAffordance.None },
			}, (callback2())),

			BottomRow = React.createElement(View, {
				Size = UDim2.new(1, -tokens.Size.Size_400, 0, tokens.Size.Size_500),
				tag = "stroke-standard stroke-muted radius-circle bg-surface-100",
				LayoutOrder = 2,
				onActivated = onActivated2,
				stateLayer = { affordance = StateLayerAffordance.None },
			}, {
				Swatches = React.createElement(BottomRowSwatches, {
					colors = bottom,
					paddingHorizontal = size_100,
					swatchWidth = size_350_2,
					swatchHeight = size_400_2,
					swatchCenterY = tokens.Size.Size_250,
				}),
			}),
		}
	)
end

return BrickColorPicker