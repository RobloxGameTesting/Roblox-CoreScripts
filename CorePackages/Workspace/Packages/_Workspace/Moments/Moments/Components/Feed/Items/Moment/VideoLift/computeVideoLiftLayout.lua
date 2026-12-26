local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)

local getCommentsVideoLift = require(Moments.Components.Comments.Sheet.getCommentsVideoLift)

local TweenService = game:GetService("TweenService")

local getFitSize = MomentsCommon.Utils.getFitSize

local Quad = Enum.EasingStyle.Quad

local function getDisplayedHeight(data) -- 1 equivalent call inferred from this helper
	local resolution = data.resolution
	if data.scaleType ~= Enum.ScaleType.Fit or resolution == nil then
		return data.itemSize.Y
	end
	return data.itemSize.Y * getFitSize(data.itemSize, resolution).Y.Scale
end

local function computeVideoLiftLayout(data)
	local lift = data.lift
	local itemSize = data.itemSize
	if lift.progress <= 0 or itemSize.X <= 0 or itemSize.Y <= 0 then
		return nil
	end

	local sum = lift.bandTop + data.padding
	local difference = lift.bandBottom - data.padding - sum
	if difference <= 0 then
		return nil
	end
	local clamped = math.min(difference / getDisplayedHeight(data), 1) -- inferred equivalent call
	local y = sum + difference / 2 - (data.itemTop + itemSize.Y / 2)
	local value = TweenService:GetValue(math.min(lift.progress, 1), Quad, Enum.EasingDirection.In)
	return {
		scale = 1 + (clamped - 1) * value,
		offsetY = y * value,
		cornerRadius = if clamped < 1 then data.cornerRadius * value else 0,
	}
end

return computeVideoLiftLayout