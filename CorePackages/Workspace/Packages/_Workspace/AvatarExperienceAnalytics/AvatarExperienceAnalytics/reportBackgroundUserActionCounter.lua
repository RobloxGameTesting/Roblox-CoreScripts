local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local Constants = require(script.Parent.Constants)
local sendAXCounterV2 = require(script.Parent.sendAXCounterV2)

local AvatarBackground = AvatarExperienceCommon.Constants.ASSET_TYPE_NAME_TO_ID_STRING.AvatarBackground

local backgrounds = {
	Equip = Constants.AVATAR_EVENT_COUNTER_NAME.AXEquipBackground,
	Unequip = Constants.AVATAR_EVENT_COUNTER_NAME.AXUnequipBackground,
	TryOn = Constants.AVATAR_EVENT_COUNTER_NAME.AXTryOnBackground,
	RemoveTryOn = Constants.AVATAR_EVENT_COUNTER_NAME.AXRemoveTryOnBackground,
}

local ReportBackgroundUserActionCounter = {}

function ReportBackgroundUserActionCounter.report(key: string)
	sendAXCounterV2(backgrounds[key])
end

function ReportBackgroundUserActionCounter.reportIfAvatarBackgroundAsset(p: string, kind: string?, p2: string?)
	if AvatarBackground and kind == "Asset" and p2 == AvatarBackground then
		ReportBackgroundUserActionCounter.report(p)
	end
end

return ReportBackgroundUserActionCounter