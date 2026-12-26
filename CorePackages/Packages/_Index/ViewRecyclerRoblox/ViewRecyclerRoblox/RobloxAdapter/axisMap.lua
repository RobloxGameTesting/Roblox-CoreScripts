local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local Axis = ViewRecycler.Axis

local AxisMap = {}

function AxisMap.mainOf(vector: Vector2, p): number
	return if p == Axis.X then vector.X else vector.Y
end

function AxisMap.crossOf(vector: Vector2, p): number
	return if p == Axis.X then vector.Y else vector.X
end

function AxisMap.positionFor(options, p, value: number?): UDim2
	local crossAxisIndex = options.crossAxisIndex or 1
	local crossAxisCount = options.crossAxisCount or 1
	local ratio = (crossAxisIndex - 1) / crossAxisCount
	local ratio2 = (crossAxisIndex - 1) * (options.crossAxisSpacing or 0) / crossAxisCount
	local sum = options.startOffset + (value or 0)

	if p == Axis.X then
		return UDim2.new(0, sum, ratio, ratio2)
	end
	return UDim2.new(ratio, ratio2, 0, sum)
end

function AxisMap.sizeFor(options, p, flag: boolean): UDim2
	local crossAxisCount = options.crossAxisCount or 1
	local step = 1 / crossAxisCount
	local ratio = -(crossAxisCount - 1) * (options.crossAxisSpacing or 0) / crossAxisCount
	local length = if flag then 0 else options.length

	if p == Axis.X then
		return UDim2.new(0, length, step, ratio)
	end
	return UDim2.new(step, ratio, 0, length)
end

function AxisMap.canvasSizeFor(p: number, p2): UDim2
	return if p2 == Axis.X then UDim2.fromOffset(p, 0) else UDim2.fromOffset(0, p)
end

return AxisMap