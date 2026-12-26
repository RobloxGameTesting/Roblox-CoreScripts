local Foundation = script:FindFirstAncestor("Foundation")

local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverSide = require(Foundation.Enums.PopoverSide)

local Types = require(Foundation.Providers.StudioPanels.Types)

local function getPanelPosition(p, p2, vector2: Vector2?, value: number?, value2: number?)
	local offset = 0
	local offset2 = 0
	local v = p
	local v2 = p2

	if type(p) == "table" then
		offset = p.offset
		v = p.position
	end
	if type(p2) == "table" then
		offset2 = p2.offset
		v2 = p2.position
	end

	local previousOffset = offset2
	local x = offset + (value2 or 0)
	local x2 = 0
	if v2 == PopoverAlign.Center then
		x2 = 0.5

		offset2 = 0
	elseif v2 == PopoverAlign.End then
		x2 = 1
		offset2 = -offset2
	end

	local vector2_2, vector2_3, vector2_4
	if v == PopoverSide.Top then
		vector2_2 = Vector2.new(offset2, -x)
		vector2_3 = Vector2.new(x2, 0)
		vector2_4 = Vector2.new(x2, 1)
	elseif v == PopoverSide.Bottom then
		vector2_2 = Vector2.new(offset2, x)
		vector2_3 = Vector2.new(x2, 1)
		vector2_4 = Vector2.new(x2, 0)
	elseif v == PopoverSide.Left then
		vector2_2 = Vector2.new(-x, offset2)
		vector2_3 = Vector2.new(0, x2)
		vector2_4 = Vector2.new(1, x2)
	elseif v == PopoverSide.Right then
		vector2_2 = Vector2.new(x, offset2)
		vector2_3 = Vector2.new(1, x2)
		vector2_4 = Vector2.new(0, x2)
	end

	local v3 = value or 0
	if v3 > 0 then
		local isTop = v == PopoverSide.Top or v == PopoverSide.Bottom
		local v4 = v3 * 2
		local v5 = v3 * 2
		if isTop then
			v4 += previousOffset
			v5 += x
		else
			v4 += x
			v5 += previousOffset
		end

		vector2_2 += Vector2.new(
			vector2_4.X * v4 - v3,
			vector2_4.Y * v5 - v3
		)
	end

	if vector2 then
		vector2_2 = vector2
		vector2_3 = Vector2.zero
	end

	return { targetAnchorPoint = vector2_3, subjectAnchorPoint = vector2_4, offset = vector2_2 }
end

return getPanelPosition