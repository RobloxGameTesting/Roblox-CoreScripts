local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local SocialExperienceJoin = require(parent.SocialExperienceJoin)
local useJoinUserInExperience = SocialExperienceJoin.useJoinUserInExperience

local DataHydration = require(parent.DataHydration)

local useCTAForRow = require(SocialTabsPage.Hooks.useCTAForRow)
local Types = require(SocialTabsPage.Common.Types)

local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local v = {
	userPresenceType = DataHydration.Presence.PresenceEnums.PresenceType.Offline,
	lastLocation = "",
}

local function RowDataProvider(data)
	local getPresenceByUserId = useGetPresenceByUserId(data.entity.id)
	local presence = getPresenceByUserId or v

	local userPresenceType = presence.userPresenceType

	local joinUserInExperience = useJoinUserInExperience(data.entity.id, { presence = presence })
	local primaryCta = useCTAForRow(data.ctaResult, data.actionHandlers, data.entity.id, joinUserInExperience)

	return data.createRow({
		presence = userPresenceType,
		primaryCta = primaryCta,
	})
end

return React.memo(RowDataProvider)