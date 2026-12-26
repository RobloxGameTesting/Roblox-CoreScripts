local LocalizationService = game:GetService("LocalizationService")
local AppStartup = script:FindFirstAncestor("AppStartup")
local parent = AppStartup.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)

local AppLinking = require(parent.RoactServiceTags).AppLinking
local AppLogging = require(parent.RoactServiceTags).AppLogging
local AppAppLifecycleObserverService = require(parent.RoactServiceTags).AppAppLifecycleObserverService
local AppStartupMessageService = require(parent.RoactServiceTags).AppStartupMessageService
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useDesignTokens = require(parent.Style).useDesignTokens
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useAppFocusRoot = FocusNavigationUtils.useAppFocusRoot
local StartupMessageLocalizationKeys = require(script.Parent.StartupMessageLocalizationKeys)

local defineFastFlag = game:DefineFastFlag("ShowStartupMessageOnUnhide", false)
local defineFastFlag2 = game:DefineFastFlag("StartupMessagePassOsVersionParams", false)
local defineFastFlag3 = game:DefineFastFlag("StartupMessageValidateLocalizationKeys", false)
local startupMessageActionButtonEnabled = game:GetEngineFeature("StartupMessageActionButtonEnabled")

local function selectScreenSize(p)
	return p.ScreenSize
end

local function isKnownLocalizationKey(localizationKey: string?): boolean -- 4 equivalent calls inferred from this helper
	return localizationKey ~= nil and StartupMessageLocalizationKeys[localizationKey] == true
end

local function useStartupMessageProps()
	local roactService = useRoactService(AppLinking)
	local roactService2 = useRoactService(AppLogging)

	local roactService3 = if defineFastFlag then useRoactService(AppAppLifecycleObserverService) else nil

	local roactService4 = useRoactService(AppStartupMessageService)
	local screenSize = useSelector(selectScreenSize)
	local dispatch = useDispatch()
	local overlayColor = useDesignTokens(function(p)
		return p.Color.Common.Scrim
	end)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)

	local v = if defineFastFlag
		then React.useCallback(function()
			setState(false)
			setState2(false)
		end, {})
		else nil

	if defineFastFlag then
		React.useEffect(function()
			if not roactService3 then
				return
			end

			local onUnhideConnection = roactService3.OnUnhide:Connect(v)
			return function()
				if onUnhideConnection then
					onUnhideConnection:Disconnect()
				end
			end
		end, { roactService3, v })
	end

	local startupMessage = roactService4:getStartupMessage()

	local flag = false

	if
		defineFastFlag3
		and startupMessage
		and (
			not isKnownLocalizationKey(startupMessage.titleLocalizationKey) -- inferred equivalent call
			or not isKnownLocalizationKey(startupMessage.bodyLocalizationKey) -- inferred equivalent call
		)
	then
		startupMessage = nil
		flag = true
	end

	local displayStartupMessage = if startupMessage and not state then true else false
	local message = startupMessage or {}
	local titleLocalizationKey = message.titleLocalizationKey
	local bodyLocalizationKey = message.bodyLocalizationKey

	local actionButtonLocalizationKey
	if startupMessageActionButtonEnabled then
		actionButtonLocalizationKey = message.actionButtonLocalizationKey
	end

	if defineFastFlag3 and actionButtonLocalizationKey and not isKnownLocalizationKey(actionButtonLocalizationKey) then -- inferred equivalent call
		actionButtonLocalizationKey = nil
		flag = true
	end
	local loggingEventName = message.loggingEventName
	local links = message.links or {}
	if defineFastFlag3 then
		local filtered = Dash.filter(links, function(link)
			return isKnownLocalizationKey(link.localizationKey) -- inferred equivalent call
		end)
		if #filtered < #links then
			flag = true
		end
		links = filtered
	end

	local localization = useLocalization(Dash.map(links, function(link)
		return link.localizationKey
	end))
	local reduced = Dash.reduce(links, function(p, value, key)
		return Dash.append(p, {
			{
				label = localization[key],
				url = value.url,
			},
		})
	end, {})

	local date = message.date

	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local date2 = tonumber(message.date)
	if date2 then
		local dateTime = DateTime.fromUnixTimestamp(date2)
		date = dateTime:FormatUniversalTime("LL", robloxLocaleId)
	end

	local bodyText = bodyLocalizationKey and {
		bodyLocalizationKey,
		date = date,
		currentOsVersion = if defineFastFlag2 then message.currentOsVersion else nil,
		minimumOsVersion = if defineFastFlag2 then message.minimumOsVersion else nil,
	}
	local v2 = {
		titleText = titleLocalizationKey,
		bodyText = bodyText,
		buttonText = "CommonUI.Messages.Action.Dismiss",

		actionButtonText = actionButtonLocalizationKey,
	}
	local localizedStrings = useLocalization(v2)

	local onDismissed = React.useCallback(function()
		setState(true)
	end, {})

	local function onActionButtonActivated()
		roactService4:executeActionButton()
	end

	local onOpenUrl = React.useCallback(function(detail: string, title: string)
		roactService:isURLRegistered(detail):andThen(function(flag)
			if flag then
				if roactService:isInternalDlicEnabled() then
					local internalDlic = roactService:createInternalDlic(
						detail,
						roactService.DeepLinkSource.LuaInternal
					)
					roactService:detectDeeplinkIntent(internalDlic)
				else
					roactService:detectURL(detail)
				end
			else
				local v = {
					name = AppPage.GenericWebPage,
					detail = detail,
					extraProps = { title = title },
				}
				if FFlagSignalsNavP3Dispatch then
					navigationCommands.down(navigationCommands.fromLegacyPage(v))
				else
					dispatch(navigateDown(v))
				end
			end
		end)
	end, { dispatch, roactService })

	local focusNavRef = useAppFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		isAutoFocusRoot = true,
		isFocusable = not state,
	})

	React.useEffect(function()
		if not state2 and displayStartupMessage and loggingEventName then
			roactService2:logEphemeralCounterEvent({
				eventName = loggingEventName,
				backends = { "EphemeralCounter" },
				lastUpdated = { 24, 2, 18 },
				description = "Startup Message Displayed Event",
			})
			setState2(true)
		end
	end, { state2, displayStartupMessage, loggingEventName })

	React.useEffect(function()
		if flag then
			roactService2:logEphemeralCounterEvent({
				eventName = "StartupMessageUnknownLocalizationKey",
				backends = { "EphemeralCounter" },
				lastUpdated = { 26, 12, 3 },
				description = "Startup message, link or action button dropped for a key not in StartupMessageLocalizationKeys",
			})
		end
	end, { flag })

	return {
		displayStartupMessage = displayStartupMessage,
		screenSize = screenSize,
		message = message,
		localizedStrings = localizedStrings,
		localizedLinks = reduced,
		overlayColor = overlayColor,
		onDismissed = onDismissed,
		onOpenUrl = onOpenUrl,
		onActionButtonActivated = if startupMessageActionButtonEnabled then onActionButtonActivated else nil,

		focusNavRef = focusNavRef,
	}
end

return useStartupMessageProps