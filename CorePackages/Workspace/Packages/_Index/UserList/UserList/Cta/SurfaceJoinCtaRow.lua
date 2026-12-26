local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local FriendsCommon = require(parent.FriendsCommon)
local DataHydration = require(parent.DataHydration)
local Enums = require(UserList.Common.Enums)
local Types = require(UserList.Common.Types)

local useGetPresenceByUserId = FriendsCommon.Hooks.useGetPresenceByUserId
local InGame = DataHydration.Presence.PresenceEnums.PresenceType.InGame
local useCtaForRow = require(UserList.Hooks.useCtaForRow)
local useProfileCta = require(UserList.Hooks.useProfileCta)
local composeCtaRow = require(script.Parent.composeCtaRow)
local FFlagUserListCanonicalCtaAnalytics = require(UserList.Flags.FFlagUserListCanonicalCtaAnalytics)

local function SurfaceJoinCtaRow(data)
	local id = data.entity.id
	local ctaConfig = data.ctaConfig
	local join = ctaConfig.join
	local profileCta, v = useProfileCta(id)
	local getPresenceByUserId = useGetPresenceByUserId(id)

	local universeId = if getPresenceByUserId then getPresenceByUserId.universeId else nil
	local isInExperience = getPresenceByUserId ~= nil
		and getPresenceByUserId.userPresenceType == InGame
		and universeId ~= nil
		and universeId ~= ""
	local onActivated = join.onActivated
	local result = React.useMemo(function()
		return {
			joinExperience = function()
				onActivated(id)
			end,
			isInExperience = isInExperience,
			isLoading = false,
		}
	end, { id, isInExperience, onActivated })

	local ctaForRow = useCtaForRow(
		profileCta,
		v,
		data.actionHandlers,
		id,
		ctaConfig,
		result,
		if FFlagUserListCanonicalCtaAnalytics then data.index else nil
	)

	local primaryCta = ctaForRow.primaryCta
	if
		primaryCta
		and primaryCta.type == Enums.ButtonTypes.Join
		and join.isVisible
		and not join.isVisible(getPresenceByUserId)
	then
		primaryCta = nil
	end

	local isLoading = ctaForRow.isLoading
	if isLoading and join.isJoinExpected and not join.isJoinExpected(id, getPresenceByUserId) then
		isLoading = false
	end

	return composeCtaRow(data, ctaConfig, getPresenceByUserId, {
		isSelfProfileCta = if FFlagUserRowCtaAnalytics then ctaForRow.isSelfProfileCta else nil,
		primaryCta = primaryCta,
		secondaryCta = ctaForRow.secondaryCta,
		isLoading = isLoading,
	})
end

return React.memo(SurfaceJoinCtaRow)