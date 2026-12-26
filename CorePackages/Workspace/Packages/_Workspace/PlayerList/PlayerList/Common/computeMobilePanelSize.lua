local parent = script.Parent.Parent
local Constants = require(parent.Common.Constants)

local function lerpRange(p: number, p2: number, p3: number, p4: number, p5: number): number -- 2 equivalent calls inferred from this helper
	return (p - p2) * (p5 - p4) / (p3 - p2) + p4
end

local function computeMobilePanelSize(vector: Vector2, p: number, p2: number, y: number?): Vector2
	local min = math.min(vector.X, vector.Y)
	local max = math.max(vector.X, vector.Y)
	local PANEL_BORDER = Constants.PANEL_BORDER
	local lerpedRange = lerpRange(min, 320, 375, 270, 330) -- inferred equivalent call
	local lerpedRange2 = lerpRange(max, 480, 670, 434, 480) -- inferred equivalent call
	local v
	if lerpedRange > Constants.PANEL_SIZE_MIN_CAP then
		v = p
	else
		v = math.clamp(lerpedRange, math.min(270, min - PANEL_BORDER), Constants.PANEL_SIZE_MIN_CAP)
	end

	local v2
	if lerpedRange2 > Constants.PANEL_SIZE_MAX_CAP then
		v2 = p2
	else
		v2 = math.clamp(lerpedRange2, math.min(434, max - PANEL_BORDER), Constants.PANEL_SIZE_MAX_CAP)
	end

	local x = if vector.X > vector.Y then v2 else v
	local y2 = if vector.Y > vector.X then v2 else v
	if y ~= nil then
		y2 = math.min(y2, math.max(0, vector.Y - y))
	end
	return Vector2.new(x, y2)
end

return computeMobilePanelSize