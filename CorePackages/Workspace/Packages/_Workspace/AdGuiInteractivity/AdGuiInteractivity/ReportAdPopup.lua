local parent = script.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local Roact = require(parent2.Roact)
local UIBlox = require(parent2.UIBlox)
local AdsDisplayOrder = require(parent.AdsDisplayOrder)
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
local LocalizationService = game:GetService("LocalizationService")
local LocalizationProvider = require(parent2.Localization).LocalizationProvider
local Localization = require(parent2.RobloxAppLocales).Localization
local DefaultTwoStepReportFlow = require(parent2.GenericAbuseReporting.DefaultTwoStepReportFlow)
local Players = game:GetService("Players")
local ScreenshotManager = require(parent2.Screenshot).ScreenshotManager
local HttpService = game:GetService("HttpService")
local getAppFeaturePolicies = require(parent2.UniversalAppPolicy).getAppFeaturePolicies
local LoggingProtocol = require(parent2.LoggingProtocol)
local default = LoggingProtocol.default

local ReportAdFooter = require(parent.ReportAdFooter)

local Flags = require(script.Parent.Flags)
local enableHideReportAdModalDuringScreenshot = Flags.GetEnableHideReportAdModalDuringScreenshot()

local AdsInteractivityTelemetry = require(parent.AdsInteractivityTelemetry)

local reportCategories = {
	{
		localizationKey = "CoreScripts.Ads.Label.InappropriateAd",
		value = "ABUSE_CATEGORY_INAPPROPRIATE_AD",
	},
}

function buildReport(userId: number, data: string, data2: string, data3: string, data4: string): string
	local value = {
		tags = {
			ENTRY_POINT = {
				valueList = {
					{ data = "in-experience" },
				},
			},

			SUBMITTER_USER_ID = {
				valueList = {
					{ data = tostring(userId) },
				},
			},

			REPORTED_ABUSE_CATEGORY = {
				valueList = {
					{ data = data2 },
				},
			},

			PLACE_ID = {
				valueList = {
					{ data = tostring(game.PlaceId) },
				},
			},

			REPORTER_COMMENT = {
				valueList = {
					{ data = data3 },
				},
			},

			REPORTED_ABUSE_VECTOR = {
				valueList = {
					{ data = "ad" },
				},
			},

			SCREENSHOT_ID = {
				valueList = {
					{ data = data },
				},
			},

			IDENTIFIED_ADS = {
				valueList = {
					{ data = data4 },
				},
			},
		},
	}
	return HttpService:JSONEncode(value)
end

function ReportAdPopup(props)
	local report = ""
	local value = { table.clone(props.adInfo) }
	local json = HttpService:JSONEncode(value)

	local v = true
	local appFeaturePolicies = getAppFeaturePolicies()
	if appFeaturePolicies ~= nil then
		local showIllegalContentReportingUI = appFeaturePolicies.getShowIllegalContentReportingUI()
		v = showIllegalContentReportingUI ~= nil and showIllegalContentReportingUI
	else
		default:logRobloxTelemetryEvent(
			{
				eventName = "UniversalAppPolicyCallFailed",
				backends = { LoggingProtocol.TelemetryBackends.Points },
				throttlingPercentage = Flags.GetFIntUniversalAppPolicyFailureTelemetryThrottleHundredthsPercent(),
				lastUpdated = { 24, 8, 22 },
				description = "Call to UniversalAppPolicy (GUAC) failed in Report Ad popup",
			},
			nil,
			{
				assetId = value[1].assetId,
				encryptedAdTrackingData = value[1].encryptedAdTrackingData,
				encryptionMetadata = value[1].encryptionMetadata,
			}
		)
	end

	local onSubmit = React.useCallback(function(data, data2): boolean
		if enableHideReportAdModalDuringScreenshot then
			props.onClose()
		end
		ScreenshotManager:TakeScreenshotWithCallback(function(data3)
			local localPlayer = Players.LocalPlayer
			if localPlayer ~= nil then
				report = buildReport(localPlayer.UserId, data3, data, data2, json)
				Players:ReportAbuseV3(localPlayer, report)
				local logReportAdEvent = AdsInteractivityTelemetry.logReportAdEvent
				logReportAdEvent("submit")
			end
		end, nil)
		if enableHideReportAdModalDuringScreenshot and props.onOpen then
			props.onOpen()
		end

		return true
	end, {})

	local element = Roact.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			Roact.createElement("UIPadding", { PaddingBottom = UDim.new(0, 20) }),
			Roact.createElement(
				AppStyleProvider,
				{
					style = { themeName = "Dark", fontName = "Gotham" },
				},
				{
					AbuseReportFlow = Roact.createElement(DefaultTwoStepReportFlow, {
						analyticsContext = "Ad",
						onCloseProps = {
							hasPreviousSteps = false,
							onAbandon = function()
								local logReportAdEvent = AdsInteractivityTelemetry.logReportAdEvent
								logReportAdEvent("close")
								props.onClose()
							end,
						},
						onSubmitProps = {
							hasNextSteps = false,
							onSubmit = onSubmit,
						},
						onComplete = props.onClose,
						reportCategories = reportCategories,
						reportCategoryDefaultKey = reportCategories[1].value,
						isReportCategoryReadonly = true,
						localizationKeys = {
							formTitle = "CoreScripts.Ads.Label.ReportAd",
							completeTitle = "Feature.ReportAbuse.Title.SelectInSceneThankYou",
							completeDescription = "Feature.ReportAbuse.Label.SelectInSceneComplete",
						},
						scaleDialog = {
							X = 0.8,
							Y = 1,
						},
						footerContent = function()
							if v then
								return Roact.createElement(ReportAdFooter, {
									assetId = value[1].assetId,
								})
							end
							return nil
						end,
					}),
				}
			),
		}
	)

	return Roact.createElement(
		"ScreenGui",
		{
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = AdsDisplayOrder.Modal,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			AutoLocalize = false,
			Enabled = props.showReportAdPopup,
		},
		Roact.createElement("Frame", {
			Position = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.new(1, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
		}, {
			Roact.createElement("Frame", {
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.new(0.8, 0, 0.6, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
			}, { element }),
		})
	)
end

return ReportAdPopup