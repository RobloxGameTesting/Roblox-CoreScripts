local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)

local ColorInputMode = require(Foundation.Enums.ColorInputMode)

local function createInputConfigs(object, object2, value, value2, handler, handler2, handler3, handler4, _)
	local mapped = Dash.map({ "R", "G", "B" }, function(key: string)
		return {
			key = key,
			component = key:lower(),
			value = object:map(function(value)
				return value[key:lower()]
			end),
			handler = handler,
			minimum = 0,
			maximum = 255,
			step = 1,
		}
	end)

	local clone = table.clone(mapped)
	table.insert(clone, {
		key = "A",
		value = value2,
		handler = handler4,
		minimum = 0,
		maximum = 1,
		step = 0.01,
		precision = 3,
	})

	local mapped2 = Dash.map({ "H", "S", "V" }, function(key: string)
		return {
			key = key,
			component = key:lower(),
			value = object2:map(function(value)
				return value[key:lower()]
			end),
			handler = handler2,
			minimum = 0,
			maximum = if key == "H" then 360 else nil,
		}
	end)

	local list = {
		{
			key = tostring(ColorInputMode.Hex),
			value = value,
			handler = handler3,
			placeholder = "#000000",
			width = UDim.new(1, 0),
		},
	}

	return {
		[ColorInputMode.RGB] = mapped,
		[ColorInputMode.RGBA] = clone,
		[ColorInputMode.HSV] = mapped2,
		[ColorInputMode.Hex] = list,
	}
end

return { createInputConfigs = createInputConfigs }