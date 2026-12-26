local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local setPromptDismissedInPageScope = require(parent.PromptsServerDrivenUi).setPromptDismissedInPageScope
local SocialUpsell = require(parent.SocialUpsell)
local startFacialAgeEstimation = SocialUpsell.Thunks.startFacialAgeEstimation
local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local SurfaceName = RobloxSubscriptionPurchaseApp.SurfaceName
local SurfaceContext = RobloxSubscriptionPurchaseApp.SurfaceContext
local SubscriptionGrantType = RobloxSubscriptionPurchaseApp.SubscriptionGrantType
local claimTrial = RobloxSubscriptionPurchaseApp.Network.claimTrial

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch
local FFlagRobloxPlusUpsellRefreshOnComplete = SharedFlags.FFlagRobloxPlusUpsellRefreshOnComplete
local FFlagSduiDismissPromptPageScope = SharedFlags.FFlagSduiDismissPromptPageScope

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase

local urlBuilder = UrlBuilder.new({
	base = UrlBase.WWW,
	path = "plus",
	query = {
		{ name = "faeFreeTrialConfirmation", value = "true", optional = false },

		{
			name = "t",
			value = "{t}",
			optional = false,
		},
	},
})

local function SduiOpenFaeTrialUpsellAction(p, _, data)
	local dispatch = data.dependencies.dispatch
	local localization = data.dependencies.localization

	local actionParams = FFlagRobloxPlusUpsellRefreshOnComplete and p and p.actionParams or nil

	local promptType = if FFlagRobloxPlusUpsellRefreshOnComplete then actionParams and actionParams.promptType else nil

	local title = localization:Format("Feature.RobloxSubscription.Title.AgeCheckTrial")
	local description = localization:Format("Feature.RobloxSubscription.Description.AgeCheckTrial")
	local ctaText = localization:Format("Feature.FAE.Action.Continue")

	local v = {
		name = AppPage.RobloxSubscriptionUpsell,
		extraProps = {
			purchaseUIOptions = {
				title = title,
				description = description,
				ctaText = ctaText,
				skipGuacPolicy = true,
				showLegalDisclosure = true,
				noPurchaseMethodRequired = true,
			},
			surfaceName = SurfaceName.HomepageFaeTrialBanner,
			surfaceContext = SurfaceContext.InApp,
			onCtaOverride = function(callback, p)
				local function openConfirmationWebview(onClose)
					local v = {
						name = AppPage.GenericWebPage,
						detail = urlBuilder({ t = tostring(os.time()) }),
						extraProps = {
							title = "",
							onClose = onClose,
						},
					}
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.down(navigationCommands.fromLegacyPage(v))
					else
						dispatch(NavigateDown(v))
					end
				end

				local function onFaeSuccess()
					claimTrial(SubscriptionGrantType.FaeFreeTrial)
						:andThen(function()
							local v = callback
							if FFlagRobloxPlusUpsellRefreshOnComplete then
								v = function()
									local sduiApiStore = getSduiApiStore()
									local dismissEntry = sduiApiStore.dismissEntry
									if FFlagSduiDismissPromptPageScope then
										if typeof(promptType) == "string" then
											if dismissEntry then
												dismissEntry(promptType)
											end

											if typeof(data.configKey) == "string" and data.configKey ~= "" then
												setPromptDismissedInPageScope(data.configKey, promptType)
											end
										end
									elseif dismissEntry and typeof(promptType) == "string" then
										dismissEntry(promptType)
									end

									callback()
								end
							end

							task.delay(1, function()
								openConfirmationWebview(v)
							end)
						end)
						:catch(function(err)
							data.dependencies.logger.reportError(SduiErrorType.ActionNetworkRequestFailed, {
								name = SduiActionType.OpenFaeTrialUpsell,
								message = `claimTrial failed: {SduiParseHelpers.stringifyValue(err)}`,
							}, data.appPage)
						end)
				end

				dispatch(startFacialAgeEstimation(
					"FacialAgeEstimationHomepagePlusFreeTrialBanner",
					onFaeSuccess,
					p,
					"HomepagePlusFreeTrialBanner",
					false,
					true
				))
			end,
		},
	}

	if FFlagSignalsNavP3Dispatch then
		navigationCommands.down(navigationCommands.fromLegacyPage(v))
	else
		dispatch(NavigateDown(v))
	end
end

return SduiOpenFaeTrialUpsellAction