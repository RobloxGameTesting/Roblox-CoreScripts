local AppStorageService = game:GetService("AppStorageService")

local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent
local SharedFlags = require(parent.SharedFlags)

local FFlagEdpGameLeavePromptsHandlerEnabled = SharedFlags.FFlagEdpGameLeavePromptsHandlerEnabled
local FFlagSplitPaneEducationalTour = SharedFlags.FFlagSplitPaneEducationalTour
local FFlagPlusUpsellSheetHomePrompt = require(ServerTriggeredModals.Flags.FFlagPlusUpsellSheetHomePrompt)
local fFlagTTOnboardingSheet = require(parent.RobloxSubscriptionPurchaseApp).Flags.FFlagTTOnboardingSheet
local FFlagAppThemeChristmas2026 = require(parent.SharedFlags.FFlagAppThemeChristmas2026)
local FFlagAppThemeChristmas2026ForAll = require(parent.SharedFlags.FFlagAppThemeChristmas2026ForAll)

local FFlagUIScaleDiscoveryEducation = SharedFlags.FFlagUIScaleDiscoveryEducation
local Promise = require(parent.Promise)
local NotificationsUpsell = require(parent.NotificationsUpsell)
local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies
local PromptsEntryPoint = require(script.Parent.PromptsEntryPoint)

local AppPage = RobloxAppEnums.AppPage

local defineFastInt = game:DefineFastInt("PushNotificationsUpsellPromptsClientAttributesTimeoutMs", 1000)

local lastHomePageSessionTimestamp
local count = 0

local function homePageSessionOrdinalFor(homePageSessionTimestamp: number?) -- 1 equivalent call inferred from this helper
	if homePageSessionTimestamp ~= nil and homePageSessionTimestamp ~= lastHomePageSessionTimestamp then
		lastHomePageSessionTimestamp = homePageSessionTimestamp
		count += 1
	end

	return count
end

local function readStoredNumber(value: string): (boolean, number) -- 2 equivalent calls inferred from this helper
	local success, item = pcall(AppStorageService.GetItem, AppStorageService, value)
	if not success then
		return false, -1
	end

	return true, tonumber(item) or 0
end

local function getUIScaleSavedHundredths(): string?
	local isTenFootInterface = require(parent.AppCommonLib).isTenFootInterface

	if
		not isTenFootInterface()
		or not SharedFlags.FFlagUnifyConsoleSettingsPage
		or not SharedFlags.FFlagUIScaleEngineOptions
	then
		return nil
	end

	local uiScaleOption = require(parent.Responsive).UIScaleOptions.get(game:GetService("GuiService"))
	if uiScaleOption == nil then
		return nil
	end
	return tostring(uiScaleOption.savedHundredths)
end

local function getExistingHomepageClientAttributes()
	local existingHomepageClientAttributes = ({})

	if FFlagSplitPaneEducationalTour and require(parent.SplitPane).isSplitPaneTourSupported() then
		existingHomepageClientAttributes.isSplitPaneTourSupported = "true"
	end

	if
		FFlagPlusUpsellSheetHomePrompt
		and fFlagTTOnboardingSheet
		and not getAppFeaturePolicies().getDisableBlackbirdEntrypoints()
	then
		existingHomepageClientAttributes.isPlusUpsellSheetPromptSupported = "true"
	end
	if FFlagUIScaleDiscoveryEducation then
		local uiScaleSavedHundredths = getUIScaleSavedHundredths()
		if uiScaleSavedHundredths ~= nil then
			existingHomepageClientAttributes.uiScaleSavedHundredths = uiScaleSavedHundredths
		end
	end

	local success, item = pcall(AppStorageService.GetItem, AppStorageService, "KidsAccountHasResetToDefaultTheme")
	if success and typeof(item) == "string" and item ~= "" then
		existingHomepageClientAttributes.KidsAccountHasResetToDefaultTheme = item
	end
	existingHomepageClientAttributes.applicablePlusThemes = FFlagAppThemeChristmas2026 and "Christmas2026" or ""
	existingHomepageClientAttributes.applicableDeviceThemes = FFlagAppThemeChristmas2026
		and FFlagAppThemeChristmas2026ForAll
		and "Christmas2026"
		or ""

	return existingHomepageClientAttributes
end

local function getHomepagePromptsClientAttributes() -- 1 equivalent call inferred from this helper
	local existingHomepageClientAttributes = getExistingHomepageClientAttributes()

	return if next(existingHomepageClientAttributes) ~= nil then existingHomepageClientAttributes else nil
end

local function useHomepagePromptsClientAttributes(p: string, p2)
	local flag = p == PromptsEntryPoint.HomepageLaunch and not (FFlagEdpGameLeavePromptsHandlerEnabled and p2 ~= nil)
	local localUserId = useLocalUserId()
	local result = useSelector(function(p)
		return p.LaunchContext
	end)
	local homePageSessionTimestamp = useSelector(function(p)
		return p.Personalization and p.Personalization.PageSessionTimestamp[AppPage.Home]
	end)
	local state, setState = React.useState(nil)
	local userId = tonumber(localUserId) or 0

	React.useEffect(function()
		if not flag then
			return
		end

		local flag2 = true
		local launchContext = result or "Unknown"
		local homepagePromptsClientAttributes = getHomepagePromptsClientAttributes() or {} -- inferred equivalent call
		local promptShownCount = NotificationsUpsell.NotificationsUpsellConstants.LocalStorageKeys.PromptShownCount

		local sysPromptShownTimestamp = NotificationsUpsell.NotificationsUpsellConstants.LocalStorageKeys.SysPromptShownTimestamp
		local storedNumber, legacyPushPromptShownCount = readStoredNumber(promptShownCount) -- inferred equivalent call
		local storedNumber2, legacyPushSystemPromptShownTimestamp = readStoredNumber(sysPromptShownTimestamp) -- inferred equivalent call
		local homePageSessionOrdinal = homePageSessionOrdinalFor(homePageSessionTimestamp) -- inferred equivalent call
		local done = false

		local function resolveWithNativeStatus(nativePushPermissionUpsellStatus: string)
			if done then
				return
			end
			done = true

			homepagePromptsClientAttributes.nativePushPermissionUpsellStatus = nativePushPermissionUpsellStatus
			homepagePromptsClientAttributes.launchContext = launchContext
			if homePageSessionTimestamp ~= nil then
				homepagePromptsClientAttributes.homePageSessionTimestamp = tostring(homePageSessionTimestamp)
				homepagePromptsClientAttributes.homePageSessionOrdinal = tostring(homePageSessionOrdinal)
			end
			homepagePromptsClientAttributes.legacyPushHistoryReadStatus = storedNumber and storedNumber2 and "SUCCESS"
				or "ERROR"

			homepagePromptsClientAttributes.legacyPushPromptShownCount = tostring(legacyPushPromptShownCount)
			homepagePromptsClientAttributes.legacyPushSystemPromptShownTimestamp = tostring(legacyPushSystemPromptShownTimestamp)

			if flag2 then
				setState({
					attributes = homepagePromptsClientAttributes,
					homePageSessionTimestamp = homePageSessionTimestamp,
					launchContext = launchContext,
					userId = userId,
				})
			end
		end

		NotificationsUpsell.setupPushNotificationsUpsell.GetPushNotificationPermissionUpsellStatus()
			:andThen(resolveWithNativeStatus)
		Promise.delay(defineFastInt / 1000):andThen(function()
			resolveWithNativeStatus("TIMEOUT")
		end)

		return function()
			flag2 = false
		end
	end, { flag, homePageSessionTimestamp, result, userId })

	local launchContext = result or "Unknown"
	local attributes
	if
		state ~= nil
		and state.homePageSessionTimestamp == homePageSessionTimestamp
		and state.launchContext == launchContext
		and state.userId == userId
	then
		attributes = state.attributes
	end

	return if flag then attributes else nil
end

return {
	get = getHomepagePromptsClientAttributes,
	use = useHomepagePromptsClientAttributes,
	sessionClientAttribute = "homePageSessionOrdinal",
}