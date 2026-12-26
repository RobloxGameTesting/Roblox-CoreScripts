local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local DefaultTwoStepReportFlow = require(parent.GenericAbuseReporting.DefaultTwoStepReportFlow)
local UIBlox = require(parent.UIBlox)

local Button = Foundation.Button
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local ColorMode = Foundation.Enums.ColorMode
local InputSize = Foundation.Enums.InputSize
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
local useLocalization = Localization.Hooks.useLocalization

local FFlagLuaAppInterstitialAdPlayerR5 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR5)
local FFlagLuaAppStudioPrerollAdSimulation = require(InterstitialAdPlayer.Flags.FFlagLuaAppStudioPrerollAdSimulation)

local reportCategories = {
	{
		localizationKey = "CoreScripts.Ads.Label.InappropriateAd",
		value = "ABUSE_CATEGORY_INAPPROPRIATE_AD",
	},
}

local function ReportAdDialog(props)
	local localization = useLocalization({ IllegalContent = "CoreScripts.Ads.Label.IllegalContentReportingLink" })
	local illegalContentReportingUrl = props.illegalContentReportingUrl
	local callback = React.useCallback(function()
		if illegalContentReportingUrl == nil then
			return nil
		end
		local illegalContentReportingUrl2 = illegalContentReportingUrl
		return React.createElement(
			View,
			{ tag = "col size-full-0 auto-y margin-x-medium padding-top-medium" },
			{
				IllegalContent = React.createElement(Button, {
					text = localization.IllegalContent,
					variant = ButtonVariant.Link,
					size = InputSize.Small,
					onActivated = function()
						props.onOpenExternally(illegalContentReportingUrl2)
					end,
				}),
			}
		)
	end, { localization.IllegalContent, illegalContentReportingUrl, props.onOpenExternally })

	return React.createElement(AppStyleProvider, {
		style = { themeName = ColorMode.Dark },
	}, {
		Flow = React.createElement(DefaultTwoStepReportFlow, {
			analyticsContext = "Ad",
			onCloseProps = { hasPreviousSteps = false, onAbandon = props.onClose },
			onSubmitProps = { hasNextSteps = false, onSubmit = props.reportAbuse },
			onComplete = props.onClose,
			onSubmitAnalytics = if FFlagLuaAppStudioPrerollAdSimulation then props.reportAnalytics else nil,
			reportCategories = reportCategories,
			reportCategoryDefaultKey = reportCategories[1].value,
			isReportCategoryReadonly = true,
			localizationKeys = {
				formTitle = "CoreScripts.Ads.Label.ReportAd",
				completeTitle = "Feature.ReportAbuse.Title.SelectInSceneThankYou",
				completeDescription = "Feature.ReportAbuse.Label.SelectInSceneComplete",
			},
			footerContent = if illegalContentReportingUrl then callback else nil,

			isCentered = if FFlagLuaAppInterstitialAdPlayerR5 then true else nil,
		}),
	})
end

return ReportAdDialog