local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local resolveMaxCropFraction = require(MomentsCommon.Utils.resolveMaxCropFraction)

local FFlagMomentsSmartVideoFillLandscape = require(MomentsCommon.Flags.FFlagMomentsSmartVideoFillLandscape)
local FIntMomentsMaxVideoCropPercent = require(MomentsCommon.Flags.FIntMomentsMaxVideoCropPercent)

local function getSmartFillScaleType(scaleType, vector: Vector2, vector_2: Vector2?, p: number?)
	if scaleType ~= Enum.ScaleType.Fit or vector_2 == nil or vector_2.X == 0 or vector_2.Y == 0 then
		return scaleType
	end

	local maxCropFraction = resolveMaxCropFraction(
		vector,
		vector_2,
		p or math.clamp(FIntMomentsMaxVideoCropPercent, 0, 100) / 100,
		FFlagMomentsSmartVideoFillLandscape
	)
	if maxCropFraction <= 0 then
		return scaleType
	end
	if maxCropFraction >= 1 then
		return Enum.ScaleType.Crop
	end

	local ratio = vector.X / vector.Y
	local ratio2 = vector_2.X / vector_2.Y
	local max = math.max(ratio / ratio2, ratio2 / ratio)
	if max <= 1 / (1 - maxCropFraction) then
		return Enum.ScaleType.Crop
	end
	return scaleType
end

return getSmartFillScaleType