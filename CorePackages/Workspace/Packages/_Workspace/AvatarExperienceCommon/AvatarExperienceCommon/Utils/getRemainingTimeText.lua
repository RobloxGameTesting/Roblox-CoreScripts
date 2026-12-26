local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)

local function getRemainingTimeText(p, data)
	local unit = p.unit
	local flag = p.value == 1

	if unit == "days" then
		return if flag then data.daySingular else data.dayPlural
	elseif unit == "hours" then
		return if flag then data.hourSingular else data.hourPlural
	elseif unit == "minutes" then
		return if flag then data.minuteSingular else data.minutePlural
	elseif unit == "seconds" then
		return if flag then data.secondSingular else data.secondPlural
	end

	warn(`getRemainingTimeText: unexpected TimeUnit "{unit}"`)
	return nil
end

return getRemainingTimeText