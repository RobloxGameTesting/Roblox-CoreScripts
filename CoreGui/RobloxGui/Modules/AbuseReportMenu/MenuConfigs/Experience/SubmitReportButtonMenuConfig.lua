local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Types = require(AbuseReportMenu.Components.Types)
local Constants = require(AbuseReportMenu.Components.Constants)
local TnSIXPWrapper = require(AbuseReportMenu.IXP.TnSIXPWrapper)
local AbuseReportBuilder = require(AbuseReportMenu.ReportAnything.Utility.AbuseReportBuilder)
local ReportAbuseAnalytics = require(AbuseReportMenu.Analytics.ReportAbuseAnalytics)
local getToastMessageFromAbuseReason = require(AbuseReportMenu.MenuConfigs.getToastMessageFromAbuseReason)

return {
	componentType = "button",
	getIsVisible = function(_): boolean
		return true
	end,
	variant = "primary",
	getIconSrc = function(_): string
		return ""
	end,
	getButtonLabel = function(_): string
		return "SubmitButton"
	end,
	onClick = function(p, _, data)
		local abuseReason = p.abuseReason

		if abuseReason ~= nil and Players.LocalPlayer ~= nil then
			if TnSIXPWrapper.getReportAnythingExperienceEnabled() then
				local experienceReportRequest = AbuseReportBuilder.buildExperienceReportRequest({
					localUserId = Players.LocalPlayer.UserId,
					placeId = game.PlaceId,
					abuseComment = p.comment,
					abuseReason = abuseReason,
					menuEntryPoint = ReportAbuseAnalytics:getAbuseReportSessionEntryPoint(),
					variant = AbuseReportBuilder.Constants.Variant.NM,
				}, data.reportAnythingState, data.reportAnythingAnalytics.getAccumulatedParameters())

				Players:ReportAbuseV3(Players.LocalPlayer, experienceReportRequest)

				data.analyticsDispatch({ type = Constants.AnalyticsActions.SetSubmissionCompleted })
				local toastMessage = getToastMessageFromAbuseReason(abuseReason, true)
				data.onReportComplete(toastMessage)
			else
				spawn(function()
					local placeId = tostring(game.PlaceId)
					local name = "N/A"
					local description = "N/A"
					pcall(function()
						local productInfoAsync = MarketplaceService:GetProductInfoAsync(
							game.PlaceId,
							Enum.InfoType.Asset
						)
						name = productInfoAsync.Name
						description = productInfoAsync.Description
					end)
					local text = string.format(
						"User Report: \n    %s \nPlace Title: \n    %s \nPlaceId: \n    %s \nPlace Description: \n    %s \n",
						p.comment,
						name,
						placeId,
						description
					)

					Players:ReportAbuse(nil, abuseReason, text)
				end)
				data.analyticsDispatch({ type = Constants.AnalyticsActions.SetSubmissionCompleted })
				local toastMessage = getToastMessageFromAbuseReason(abuseReason)
				data.onReportComplete(toastMessage)
			end
		end
	end,
	fieldLabel = "",
	componentName = "SubmitButton",
}