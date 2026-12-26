local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local sendSocialLinksImpressionsEvent = DiscoveryAnalytics.Events.sendSocialLinksImpressionsEvent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors

local v = {}

local function SduiSocialLinksImpressionsHandler(p, list, dict, data, _: number?)
	if not data then
		p.dependencies.logger.reportError(
			SduiErrors.SduiErrorType.FailedToLogSocialLinksImpressions,
			{ name = "SduiSocialLinksImpressionsHandler", message = "Missing collectionAnalyticsData" },
			p.appPage
		)
		return
	end

	if #list == 0 or #(dict or v) == 0 then
		p.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToLogSocialLinksImpressions, {
			name = "SduiSocialLinksImpressionsHandler",
			message = `No entries to log: impressionIndexes={#list}, itemAnalyticsDatas={#(dict or v)}`,
		}, p.appPage)
		return
	end

	local list2 = {}
	local socialLinkUrls = {}
	local socialLinkTypes = {}

	for _, item in list do
		local entry = dict[item]
		if entry then
			table.insert(list2, item)
			table.insert(socialLinkUrls, entry.socialLinkUrl or "")
			table.insert(socialLinkTypes, entry.socialLinkType or "")
		end
	end

	if #list2 == 0 then
		p.dependencies.logger.reportError(
			SduiErrors.SduiErrorType.FailedToLogSocialLinksImpressions,
			{ name = "SduiSocialLinksImpressionsHandler", message = "No valid items found for impression indexes" },
			p.appPage
		)
		return
	end

	sendSocialLinksImpressionsEvent({
		item_positions = table.concat(list2, ","),
		social_link_urls = table.concat(socialLinkUrls, ","),
		social_link_types = table.concat(socialLinkTypes, ","),
		social_link_display_type = data.socialLinkDisplayType,
		assignment_id = tonumber(data.assignmentId),
		assignment_type = data.assignmentType,
		page = p.appPage,
	})
end

return SduiSocialLinksImpressionsHandler