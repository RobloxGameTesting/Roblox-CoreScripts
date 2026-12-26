local Foundation = script:FindFirstAncestor("Foundation")

local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverSide = require(Foundation.Enums.PopoverSide)

local function calculatePopoverBounds(p, p2: number, y: number, p3: number, vector: Vector2): Vector2
	if p == PopoverSide.Top or p == PopoverSide.Bottom then
		return vector + Vector2.new(y, p2 + p3)
	end
	return vector + Vector2.new(p2 + p3, y)
end

local function clampRectToScreen(rect: Rect, rect2: Rect): Rect
	local vector = rect.Max - rect.Min
	local x = math.max(rect2.Min.X, math.min(rect.Min.X, rect2.Max.X - vector.X))
	local y = math.max(rect2.Min.Y, math.min(rect.Min.Y, rect2.Max.Y - vector.Y))
	local vector2 = Vector2.new(x, y)
	return Rect.new(vector2, vector2 + vector)
end

local function isOnScreen(a: Rect, b: Rect): boolean
	if a.Min.X > b.Max.X or a.Max.X < b.Min.X or a.Min.Y > b.Max.Y or a.Max.Y < b.Min.Y then
		return false
	end
	return true
end

local function calculateSide(p, rect: Rect, rect2: Rect, vector: Vector2)
	if p == PopoverSide.Top then
		if rect.Min.Y - vector.Y < rect2.Min.Y and rect.Max.Y + vector.Y < rect2.Max.Y then
			return PopoverSide.Bottom
		end
	elseif p == PopoverSide.Bottom then
		if rect.Max.Y + vector.Y > rect2.Max.Y and rect.Min.Y - vector.Y > rect2.Min.Y then
			return PopoverSide.Top
		end
	elseif p == PopoverSide.Left then
		if rect.Min.X - vector.X < rect2.Min.X and rect.Max.X + vector.X < rect2.Max.X then
			return PopoverSide.Right
		end
	elseif p == PopoverSide.Right and rect.Max.X + vector.X > rect2.Max.X and rect.Min.X - vector.X > rect2.Min.X then
		return PopoverSide.Left
	end

	return p
end

local function calculateAlign(p, p2, rect: Rect, rect2: Rect, vector: Vector2)
	local isTop = p == PopoverSide.Top or p == PopoverSide.Bottom

	if isTop then
		if p2 == PopoverAlign.Start then
			if rect.Min.X + vector.X > rect2.Max.X then
				return PopoverAlign.End
			end
		elseif p2 == PopoverAlign.End and rect.Max.X - vector.X < rect2.Min.X then
			return PopoverAlign.Start
		end
	elseif p2 == PopoverAlign.Start then
		if rect.Min.Y + vector.Y > rect2.Max.Y then
			return PopoverAlign.End
		end
	elseif p2 == PopoverAlign.End and rect.Max.Y - vector.Y < rect2.Min.Y then
		return PopoverAlign.Start
	end

	return p2
end

local function calculatePositions(
	size,
	p: number,
	p2,
	p3: number,
	rect: Rect,
	rect2: Rect,
	p4: number,
	vector: Vector2
): (Vector2, Vector2, Vector2)
	local state = { X = 0, Y = 0 }
	local vector_2 = { X = 0, Y = 0 }
	local vector_3 = { X = 0, Y = 0 }

	local isTop = size == PopoverSide.Top or size == PopoverSide.Bottom

	local isTop2 = size == PopoverSide.Top or size == PopoverSide.Left
	local key, key2 = "X", "Y"
	local v = rect.Height
	local v2 = rect.Min.X
	local v3 = rect.Min.Y
	local v4 = vector.Y
	local v5 = vector.X
	local v6 = rect.Max.X
	local v7 = rect.Max.Y
	local v8 = rect2.Min.Y
	local v9 = rect2.Max.Y
	local min = rect2.Min.X
	local v10 = rect2.Max.X
	if isTop then
		key = "Y"
		key2 = "X"
		v = rect.Width
		v2 = rect.Min.Y
		v3 = rect.Min.X
		v4 = vector.X
		v5 = vector.Y
		v6 = rect.Max.Y
		v7 = rect.Max.X
		v8 = rect2.Min.X
		v9 = rect2.Max.X
		min = rect2.Min.Y
		v10 = rect2.Max.Y
	end

	local sum = p + p4
	if isTop2 then
		state[key] = v2 - sum - v5
		vector_2[key] = v5
	else
		state[key] = v6 + sum
		vector_2[key] = 0
	end

	if p2 == PopoverAlign.Start then
		state[key2] = v3 + p3
	elseif p2 == PopoverAlign.Center then
		state[key2] = v3 + v / 2 - v4 / 2 + p3
	else
		state[key2] = v7 + -p3
		vector_3[key2] = 1
	end

	local difference = state[key2] - vector_3[key2] * v4

	local sum2 = difference + v4
	if v8 > difference then
		vector_3[key2] = 0
		state[key2] = v8
	elseif v9 < sum2 then
		vector_3[key2] = 1
		state[key2] = v9
	end

	local difference2 = state[key2] - vector_3[key2] * v4
	local sum3 = difference2 + v4

	local max = math.max(v3, difference2)
	local min2 = math.min(v7, sum3)

	local v11
	if max <= min2 then
		v11 = (max + min2) / 2
	elseif v3 > sum3 then
		v11 = sum3 - p4
	else
		v11 = difference2 + p4
	end

	vector_2[key2] = v11 - state[key2]

	state[key] = math.clamp(
		state[key],
		min,
		math.max(v10 - v5 - sum, min)
	)

	state.X -= rect2.Min.X
	state.Y -= rect2.Min.Y

	return Vector2.new(state.X, state.Y), Vector2.new(vector_2.X, vector_2.Y), Vector2.new(vector_3.X, vector_3.Y)
end

return {
	isOnScreen = isOnScreen,
	clampRectToScreen = clampRectToScreen,
	calculateSide = calculateSide,
	calculatePositions = calculatePositions,
	calculatePopoverBounds = calculatePopoverBounds,
	calculateAlign = calculateAlign,
}