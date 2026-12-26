local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local Types = require(AmpUpsell.Common.Types)
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local navigateFromWebView = require(parent.NavigationRodux).Thunks.NavigateFromWebView
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local Selectors = require(parent.NavigationRodux).Selectors
local SharedFlags = require(parent.SharedFlags)
local FFlagAmpWizardDeepLinkReplaceOnlyWebView = require(AmpUpsell.Flags.FFlagAmpWizardDeepLinkReplaceOnlyWebView)
local FFlagEnableAmpWizardDeepLink = SharedFlags.FFlagEnableAmpWizardDeepLink

local FFlagLuaAppWizardContainerBypassNavigationLock = require(parent.SharedFlags).FFlagLuaAppWizardContainerBypassNavigationLock
local FFlagLuaAppPlayButtonWizardCloseDelay = SharedFlags.FFlagLuaAppPlayButtonWizardCloseDelay
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local getLegacyNavigationStore =
	if FFlagSignalsNavP3Dispatch then require(parent.NavigationRodux).GetLegacyNavigationStore else nil

return function(
	featureName,
	callback,
	recourseData,
	entryPointEventCtx,
	extraParameters,
	nameSpace: string?,
	skipFacialAgeEstimationWebLinkModal: boolean?,
	metadata,
	callback2,
	usePrologue: boolean?,
	prologueOptions
)
	local v = FFlagEnableAmpWizardDeepLink and metadata ~= nil and metadata.returnPage ~= nil
	return function(object)
		local v2 = {
			name = AppPage.AmpWizardContainer,
			extraProps = {
				featureName = featureName,
				recourseData = recourseData,
				entryPointEventCtx = entryPointEventCtx,
				nameSpace = nameSpace,
				extraParameters = extraParameters,
				metadata = metadata,
				completionCallback = function(a, b)
					if FFlagLuaAppPlayButtonWizardCloseDelay and callback2 then
						callback2(object, a, b)
					else
						if FFlagSignalsNavP3Dispatch then
							navigationCommands.back(if FFlagLuaAppWizardContainerBypassNavigationLock then true else nil)
						else
							object:dispatch(
								navigateBack(if FFlagLuaAppWizardContainerBypassNavigationLock then true else nil)
							)
						end
						callback(a, b)
					end
				end,
				skipFacialAgeEstimationWebLinkModal = skipFacialAgeEstimationWebLinkModal,
				usePrologue = usePrologue,
				prologueOptions = prologueOptions,
			},
		}

		if FFlagAmpWizardDeepLinkReplaceOnlyWebView and v then
			local currentPageName
			if FFlagSignalsNavP3Dispatch then
				currentPageName = getLegacyNavigationStore(false).getCurrentPageName(false)
			else
				currentPageName = Selectors.selectCurrentPageName(object:getState())
			end
			local isGenericWebPage = currentPageName == AppPage.GenericWebPage
			v = v and isGenericWebPage
		end

		if v then
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.fromWebView(navigationCommands.fromLegacyPage(v2), true)
			else
				object:dispatch(navigateFromWebView(v2, true))
			end
		elseif FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v2), true)
		else
			object:dispatch(navigateDown(v2, true))
		end
	end
end