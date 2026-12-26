local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local FriendsCommon = require(parent.FriendsCommon)
local SocialExperienceJoin = require(parent.SocialExperienceJoin)
local Types = require(UserList.Common.Types)

local useGetPresenceByUserId = FriendsCommon.Hooks.useGetPresenceByUserId
local useJoinUserInExperience = SocialExperienceJoin.useJoinUserInExperience
local useCtaForRow = require(UserList.Hooks.useCtaForRow)
local useProfileCta = require(UserList.Hooks.useProfileCta)
local composeCtaRow = require(script.Parent.composeCtaRow)
local FFlagUserListCanonicalCtaAnalytics = require(UserList.Flags.FFlagUserListCanonicalCtaAnalytics)
local FFlagUserListSurfaceExtensions = require(parent.SharedFlags).FFlagUserListSurfaceExtensions
local FFlagUserListSurfacePresenceWins = require(parent.SharedFlags).FFlagUserListSurfacePresenceWins

local function CtaRow(data)
	local id = data.entity.id
	local profileCta, v = useProfileCta(id)
	local presence = useGetPresenceByUserId(id)
	local joinUserInExperience = useJoinUserInExperience(id, { presence = presence })
	local ctaForRow = useCtaForRow(
		profileCta,
		v,
		data.actionHandlers,
		id,
		data.ctaConfig,
		joinUserInExperience,
		if FFlagUserListCanonicalCtaAnalytics then data.index else nil
	)

	if FFlagUserListSurfaceExtensions or FFlagUserRowCtaAnalytics then
		return composeCtaRow(data, data.ctaConfig, presence, ctaForRow)
	end

	local ctaConfig = data.ctaConfig
	local hasPrimaryCtaMinWidth = ctaConfig ~= nil
		and ctaConfig.showLoadingPlaceholder ~= false
		and ctaConfig.primaryCtaMinWidth ~= nil
	local ctaLoading = if ctaForRow.isLoading and hasPrimaryCtaMinWidth and ctaConfig
		then {
			minWidth = ctaConfig.primaryCtaMinWidth,
			maxWidth = ctaConfig.primaryCtaMaxWidth,
		}
		else nil

	local renderRow = data.renderRow
	if renderRow then
		local createRow = data.createRow
		return renderRow(function(p)
			local clone = table.clone(p)
			clone.presence = if presence then presence.userPresenceType else nil
			if FFlagUserListSurfacePresenceWins and p.presence ~= nil then
				clone.presence = p.presence
			end
			clone.primaryCta = ctaForRow.primaryCta
			clone.secondaryCta = ctaForRow.secondaryCta
			clone.ctaLoading = ctaLoading
			return createRow(clone)
		end, data.entity, data.index or 0)
	end

	return data.createRow({
		presence = if presence then presence.userPresenceType else nil,
		primaryCta = ctaForRow.primaryCta,
		secondaryCta = ctaForRow.secondaryCta,
		ctaLoading = ctaLoading,
	})
end

return React.memo(CtaRow)