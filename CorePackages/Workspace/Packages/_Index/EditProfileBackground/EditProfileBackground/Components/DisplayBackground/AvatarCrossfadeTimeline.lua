local TweenService = game:GetService("TweenService")

local function ease(value: number) -- 3 equivalent calls inferred from this helper
	return TweenService:GetValue(math.clamp(value, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end

local function getStandInTransparencyWhileLoading(p: number, flag: boolean) -- 2 equivalent calls inferred from this helper
	local v = p - 0.15
	if v <= 0 then
		return 1
	end
	local sum = 0.2
	if not flag then
		local v2 = 0.5 - math.cos(2 * math.pi * v / 1.6) * 0.5
		sum += v2 * 0.25
	end
	return (sum - 1) * ease(v / 0.25) + 1 -- inferred equivalent call
end

local AvatarCrossfadeTimeline = {}

function AvatarCrossfadeTimeline.sample(p: number, p2: number?, flag: boolean)
	if p2 == nil then
		return {
			avatarTransparency = 1,
			standInTransparency = getStandInTransparencyWhileLoading(p, flag), -- inferred equivalent call
			isSettled = false,
		}
	end

	local standInTransparencyWhileLoading = getStandInTransparencyWhileLoading(p2, flag) -- inferred equivalent call
	local difference = p - p2
	local v = if standInTransparencyWhileLoading >= 1 then 0 else 0.1
	return {
		avatarTransparency = 1 - ease((difference - v) / 0.2), -- inferred equivalent call
		standInTransparency = standInTransparencyWhileLoading
			+ (1 - standInTransparencyWhileLoading) * ease(difference / 0.1), -- inferred equivalent call
		isSettled = difference >= v + 0.2,
	}
end

AvatarCrossfadeTimeline.STAND_IN_DELAY_SECONDS = 0.15
AvatarCrossfadeTimeline.STAND_IN_FADE_OUT_SECONDS = 0.1
AvatarCrossfadeTimeline.AVATAR_FADE_IN_SECONDS = 0.2

return AvatarCrossfadeTimeline