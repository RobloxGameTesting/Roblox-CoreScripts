local Graphing = script:FindFirstAncestor("Graphing")

local MathUtil = require(Graphing.Util.MathUtil)
local Types = require(Graphing.Types)

local GridUtil = {}

function GridUtil.getUniformValues(options, p: number, p2: number, set)
	if p > p2 then
		p2, p = p, p2
	end

	local unit = options.Unit
	local offset = options.Offset or 0

	local start = math.ceil((p - offset) / unit - unit * 1e-9)
	local limit = math.floor((p2 - offset) / unit + unit * 1e-9)

	local uniformValues = {}
	for i = start, limit do
		local uniformValue = offset + i * unit
		if not set[uniformValue] then
			table.insert(uniformValues, uniformValue)
		end
	end
	return uniformValues
end

function GridUtil.getLogarithmicValues(options, p: number, p2: number, list)
	if p > p2 then
		p2, p = p, p2
	end

	local base = options.Base
	local subdivision = options.Subdivision or 0
	local minExponent = options.MinExponent or -10

	minExponent = math.max(minExponent, MathUtil.log(base, p))
	local max = math.max(minExponent, MathUtil.log(base, p2))

	local logarithmicValues = {}
	local lastIndex = 0

	for i = math.floor(minExponent), math.ceil(max) do
		local step = math.pow(base, i + 1 - subdivision)

		for j = math.pow(base, i), math.pow(base, i + 1), step do
			if j > p2 then
				break
			end
			if j < p or j == lastIndex then
				continue
			end
			lastIndex = j

			if not list[j] then
				table.insert(logarithmicValues, j)
			end
		end
	end

	return logarithmicValues
end

function GridUtil.getValuesValues(options, p: number, p2: number, set)
	local valuesValues = {}
	for _, value in options.Values do
		if value >= p and value <= p2 and not set[value] then
			table.insert(valuesValues, value)
		end
	end
	return valuesValues
end

function GridUtil.getValues(p, options, p2, items)
	local values = {}

	local set = {}
	if items then
		for _, item in items do
			set[item] = true
		end
	end

	local viewportRect = p2.getViewportRect()
	local v = if p == Types.AXIS_X then viewportRect.Min.X else viewportRect.Min.Y
	local v2 = if p == Types.AXIS_X then viewportRect.Max.X else viewportRect.Max.Y

	if options.Type == Types.SCALE_UNIFORM then
		values = GridUtil.getUniformValues(options, v, v2, set)
	elseif options.Type == Types.SCALE_LOGARITHMIC then
		values = GridUtil.getLogarithmicValues(options, v, v2, set)
	elseif options.Type == Types.SCALE_VALUES then
		values = GridUtil.getValuesValues(options, v, v2, set)
	else
		assert(false, `Axis schema {options.Type} not supported`)
	end

	return values
end

function GridUtil.trimRoundingError(p: number)
	local text = string.format("%.10f", p)
	local text2 = text:gsub("^0*(.-)%.?0*$", "%1")
	if text2 == "" or text2:sub(1, 1) == "." then
		text2 = "0" .. text2
	end

	return text2
end

function GridUtil.getAnchorPointForSide(side)
	if side == Types.SIDE_LEFT then
		return Vector2.new(1, 0.5)
	elseif side == Types.SIDE_RIGHT then
		return Vector2.new(0, 0.5)
	elseif side == Types.SIDE_TOP then
		return Vector2.new(0.5, 1)
	elseif side == Types.SIDE_BOTTOM then
		return Vector2.new(0.5, 0)
	end
	assert(false, `Side {side} not supported`)
end

function GridUtil.getTextAlignmentsFromAnchorPoint(vector: Vector2)
	local v
	if vector.X == 0 then
		v = Enum.TextXAlignment.Left
	elseif vector.X == 1 then
		v = Enum.TextXAlignment.Right
	else
		v = Enum.TextXAlignment.Center
	end

	local v2
	if vector.Y == 0 then
		v2 = Enum.TextYAlignment.Top
	elseif vector.Y == 1 then
		v2 = Enum.TextYAlignment.Bottom
	else
		v2 = Enum.TextYAlignment.Center
	end

	return v, v2
end

return GridUtil