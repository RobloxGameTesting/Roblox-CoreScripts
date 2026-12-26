local Corner = require(script.Parent.Corner)

local Geometry = {}

function Geometry.hasPositiveSize(vector: Vector2): boolean
	return vector.X > 0 and vector.Y > 0
end

function Geometry.resolveCenter(vector: UDim2, vector_2: Vector2): Vector2
	return Vector2.new(vector.X.Scale * vector_2.X + vector.X.Offset, vector.Y.Scale * vector_2.Y + vector.Y.Offset)
end

function Geometry.centerLimits(vector: Vector2, vector2: Vector2)
	local vector_2 = vector2 / 2
	return {
		left = vector_2.X,
		right = vector.X - vector_2.X,
		top = vector_2.Y,
		bottom = vector.Y - vector_2.Y,
	}
end

local function clampAxis(value: number, min: number, max: number): number -- 2 equivalent calls inferred from this helper
	if min >= max then
		return (min + max) / 2
	end
	return math.clamp(value, min, max)
end

function Geometry.clampToLimits(vector: Vector2, data): Vector2
	return Vector2.new(clampAxis(vector.X, data.left, data.right), clampAxis(vector.Y, data.top, data.bottom)) -- inferred equivalent call
end

function Geometry.clampCenter(vector: Vector2, vector_2: Vector2, vector2: Vector2)
	return Geometry.clampToLimits(vector, Geometry.centerLimits(vector_2, vector2))
end

local function cornerFromSides(flag: boolean, flag2: boolean) -- 2 equivalent calls inferred from this helper
	if flag then
		return if flag2 then Corner.TopLeft else Corner.BottomLeft
	end
	return if flag2 then Corner.TopRight else Corner.BottomRight
end

local function isLeftCorner(p): boolean -- 3 equivalent calls inferred from this helper
	return p == Corner.TopLeft or p == Corner.BottomLeft
end

local function isTopCorner(p): boolean -- 3 equivalent calls inferred from this helper
	return p == Corner.TopLeft or p == Corner.TopRight
end

function Geometry.nearestCorner(a: Vector2, b: Vector2)
	return cornerFromSides(a.X < b.X / 2, a.Y <= b.Y / 2) -- inferred equivalent call
end

function Geometry.fixedAxisCorner(vector2: Vector2, vector: Vector2, vector2_2: Vector2, p)
	local nearestCorner = Geometry.nearestCorner(vector2, vector)
	local centerLimits = Geometry.centerLimits(vector, vector2_2)
	local flag = centerLimits.left < centerLimits.right
	local flag2 = centerLimits.top < centerLimits.bottom

	return cornerFromSides( -- inferred equivalent call
		isLeftCorner(if flag then nearestCorner else p), -- inferred equivalent call
		isTopCorner(if flag2 then nearestCorner else p) -- inferred equivalent call
	)
end

function Geometry.cornerTarget(vector: Vector2, vector2: Vector2, p)
	local centerLimits = Geometry.centerLimits(vector, vector2)
	local x = if isLeftCorner(p) then centerLimits.left else centerLimits.right -- inferred equivalent call
	local y = if isTopCorner(p) then centerLimits.top else centerLimits.bottom -- inferred equivalent call
	return Geometry.clampToLimits(Vector2.new(x, y), centerLimits)
end

function Geometry.normalizedCenter(a: Vector2, b: Vector2): Vector2
	local x = math.clamp(a.X / b.X, 0, 1)
	local y = math.clamp(a.Y / b.Y, 0, 1)
	return Vector2.new(x, y)
end

function Geometry.normalizedCornerPosition(p): Vector2
	local x = if isLeftCorner(p) then 0 else 1 -- inferred equivalent call
	local y = if isTopCorner(p) then 0 else 1 -- inferred equivalent call
	return Vector2.new(x, y)
end

return Geometry