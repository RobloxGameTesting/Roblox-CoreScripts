local function isLandscape(vector: Vector2): boolean -- 2 equivalent calls inferred from this helper
	return vector.X > vector.Y
end

local function resolveMaxCropFraction(vector: Vector2, vector_2: Vector2?, p: number, flag: boolean): number
	if vector_2 == nil or vector.X == 0 or vector.Y == 0 then
		return 0
	end
	local landscape = isLandscape(vector_2) -- inferred equivalent call
	if landscape ~= isLandscape(vector) then -- inferred equivalent call
		return 0
	end
	if landscape and not flag then
		return 0
	end
	return p
end

return resolveMaxCropFraction