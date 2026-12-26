local AvatarExperienceTimedOptions = script:FindFirstAncestor("AvatarExperienceTimedOptions")
local parent = AvatarExperienceTimedOptions.Parent

local useWearTimeSelectedOptionViewModel = require(script.Parent.useWearTimeSelectedOptionViewModel)
local WearTimeSelectedOptionView = require(script.Parent.WearTimeSelectedOptionView)

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local function WearTimeSelectedOptionContainer(p)
	local wearTimeSelectedOptionViewModel = useWearTimeSelectedOptionViewModel(p)
	return WearTimeSelectedOptionView(wearTimeSelectedOptionViewModel)
end

return WearTimeSelectedOptionContainer