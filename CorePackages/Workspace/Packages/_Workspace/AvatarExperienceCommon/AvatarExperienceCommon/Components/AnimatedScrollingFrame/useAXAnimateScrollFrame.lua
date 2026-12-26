local UserGameSettings = UserSettings():GetService("UserGameSettings")

local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local useAnimateScrollViewToSelection = require(parent.AppBlox).useAnimateScrollViewToSelection
local defineFastInt = game:DefineFastInt("AXAnimatedScrollingFrameScrollTimeMs", 200)

local v = if defineFastInt > 0 then defineFastInt / 1000 else 0.2

local function useAXAnimateScrollFrame(p, p2: number?)
	return useAnimateScrollViewToSelection(
		p,
		if UserGameSettings.ReducedMotion then 0 else p2 or v
	)
end

return useAXAnimateScrollFrame