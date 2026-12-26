local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local UnifiedEventLogEnums = require(script.Parent.Parent.UnifiedEventLogEnums)

local byDays = {
	[0] = UnifiedEventLogEnums.MarketplaceTimedOption.PERMANENT,
	[3] = UnifiedEventLogEnums.MarketplaceTimedOption.DAYS_3,
	[7] = UnifiedEventLogEnums.MarketplaceTimedOption.DAYS_7,
	[14] = UnifiedEventLogEnums.MarketplaceTimedOption.DAYS_14,
}

function getTimedOptionForItemData(p)
	if p and p.timedOptions then
		for _, timedOption in p.timedOptions do
			if timedOption.selected then
				return byDays[timedOption.days]
			end
		end

		return UnifiedEventLogEnums.MarketplaceTimedOption.PERMANENT
	end

	return UnifiedEventLogEnums.MarketplaceTimedOption.PERMANENT
end

return getTimedOptionForItemData