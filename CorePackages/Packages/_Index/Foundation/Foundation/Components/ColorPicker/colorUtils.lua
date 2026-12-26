local Foundation = script:FindFirstAncestor("Foundation")
local Types = require(Foundation.Components.Types)

local function toColor3(options)
	if typeof(options) == "Color3" then
		return options
	end

	return Color3.fromHSV(options.H / 360, (options.S or 100) / 100, (options.V or 100) / 100)
end

local function isPartialHSV(p): boolean
	if typeof(p) == "Color3" then
		return false
	end

	return p.S == nil or p.V == nil
end

local function calculateSVFromPosition(vector: Vector2, vector_2: Vector2, vector_3: Vector2): (number, number)
	local dx = math.clamp(vector.X - vector_2.X, 0, vector_3.X)
	local dy = math.clamp(vector.Y - vector_2.Y, 0, vector_3.Y)

	local ratio = dx / vector_3.X
	local remaining = 1 - dy / vector_3.Y

	return ratio, remaining
end

local function createHSVUpdateHandler(callback, callback2, callback3, callback4, p)
	return function(hue: number, saturation: number, value: number)
		p.current = true
		callback(hue)
		callback2(saturation)
		callback3(value)

		local color = Color3.fromHSV(hue, saturation, value)
		callback4(color)

		p.current = false
	end
end

local function createColorInputChangeHandler(callback, p, callback2, callback3, callback4)
	return function(color: Color3)
		callback(color)

		if not p.current then
			local hue, saturation, value = color:ToHSV()
			callback2(hue)
			callback3(saturation)
			callback4(value)
		end
	end
end

return {
	calculateSVFromPosition = calculateSVFromPosition,
	createHSVUpdateHandler = createHSVUpdateHandler,
	createColorInputChangeHandler = createColorInputChangeHandler,
	isPartialHSV = isPartialHSV,
	toColor3 = toColor3,
}