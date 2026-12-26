local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local FFlagUserListCtaAnalyticsEnabled = require(parent.SharedFlags).FFlagUserListCtaAnalyticsEnabled
local DataHydration = require(parent.DataHydration)
local Types = require(UserList.Common.Types)

local FFlagUserListSurfacePresenceWins = require(parent.SharedFlags).FFlagUserListSurfacePresenceWins

local function composeCtaRow(data, data2, p, data3)
	local hasPrimaryCtaMinWidth = data2 ~= nil
		and data2.showLoadingPlaceholder ~= false
		and data2.primaryCtaMinWidth ~= nil
	local ctaLoading = if data3.isLoading and hasPrimaryCtaMinWidth and data2
		then {
			minWidth = data2.primaryCtaMinWidth,
			maxWidth = data2.primaryCtaMaxWidth,
		}
		else nil

	local userPresenceType = if p then p.userPresenceType else nil
	local analytics
	local onCtaActivated
	if FFlagUserRowCtaAnalytics and data2 then
		analytics = data2.analytics
		if FFlagUserListCtaAnalyticsEnabled then
			onCtaActivated = data2.onCtaActivated
		end
	end
	local renderRow = data.renderRow
	if renderRow then
		local createRow = data.createRow
		return renderRow(function(p)
			local clone = table.clone(p)
			if FFlagUserRowCtaAnalytics then
				clone.analytics = clone.analytics or analytics
				clone.isSelfProfileCta = data3.isSelfProfileCta
				clone.onCtaActivated = onCtaActivated
			end
			clone.presence = userPresenceType
			if FFlagUserListSurfacePresenceWins and p.presence ~= nil then
				clone.presence = p.presence
			end
			clone.primaryCta = data3.primaryCta
			clone.secondaryCta = data3.secondaryCta
			clone.ctaLoading = ctaLoading
			return createRow(clone)
		end, data.entity, data.index or 0)
	end

	return data.createRow({
		analytics = if FFlagUserRowCtaAnalytics then analytics else nil,
		isSelfProfileCta = if FFlagUserRowCtaAnalytics then data3.isSelfProfileCta else nil,
		onCtaActivated = if FFlagUserRowCtaAnalytics then onCtaActivated else nil,
		presence = userPresenceType,
		primaryCta = data3.primaryCta,
		secondaryCta = data3.secondaryCta,
		ctaLoading = ctaLoading,
	})
end

return composeCtaRow