local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Types = require(UserList.Common.Types)
local Enums = require(UserList.Common.Enums)
local reportCtaActivated = require(UserList.Analytics.reportCtaActivated)
local reportViewCta = require(UserList.Analytics.reportViewCta)
local FFlagUserListCanonicalCtaAnalytics = require(UserList.Flags.FFlagUserListCanonicalCtaAnalytics)
local FFlagUserListViewCtaAnalytics = require(UserList.Flags.FFlagUserListViewCtaAnalytics)

local function useCtaWithAnalyticsActivated(p, p2, userId: string?, p3: number?, flag: boolean?, callback)
	return React.useCallback(function()
		if not p or not p.onActivated then
			return
		end
		if not flag and callback then
			callback({ buttonType = p.type, userId = userId or "" })
		end

		local ctaAnalytics
		if flag then
			ctaAnalytics = FFlagUserListViewCtaAnalytics
		else
			ctaAnalytics = FFlagUserListCanonicalCtaAnalytics
		end

		if ctaAnalytics then
			if flag and p.type == Enums.ButtonTypes.View then
				reportViewCta(p2)
			else
				reportCtaActivated(p2, p.type, userId or "", p3)
			end
		end
		p.onActivated()
	end, { p, p2, userId, p3, flag, callback })
end

return useCtaWithAnalyticsActivated