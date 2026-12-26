local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local CentralOverlay = require(parent.CentralOverlay)
local useSignalState = require(parent.SignalsReact).useSignalState
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local RoactNavigation = require(parent.RoactNavigation)
local SharedFlags = require(parent.SharedFlags)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local AppPage = RobloxAppEnums.AppPage
local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore

local useModalSignalStore = require(ServerTriggeredModals.SignalStores.useModalSignalStore)
local EntryPoint = require(ServerTriggeredModals.EntryPoint)
local fetchPrompts = require(ServerTriggeredModals.SduiV2.fetchPrompts)
local PromptsEntryPoint = require(ServerTriggeredModals.SduiV2.PromptsEntryPoint)
local PromptStyle = require(ServerTriggeredModals.SduiV2.PromptStyle)
local usePromptEntries = require(ServerTriggeredModals.SduiV2.usePromptEntries)
local logPromptModalSkipped = require(ServerTriggeredModals.logPromptModalSkipped)

local FFlagSduiAllowNoConfigsBuilt = SharedFlags.FFlagSduiAllowNoConfigsBuilt
local FFlagEnableHomepagePromptsForModalsAndBanners = SharedFlags.FFlagEnableHomepagePromptsForModalsAndBanners
local FFlagPromptsImpressionUsesTitle = SharedFlags.FFlagPromptsImpressionUsesTitle
local FFlagSignalsNavP3hMisc = SharedFlags.FFlagSignalsNavP3hMisc

local withNavigationFocusIgnoringNavigation
if FFlagSignalsNavP3hMisc then
	withNavigationFocusIgnoringNavigation = require(parent.RobloxAppNavigation).withNavigationFocusIgnoringNavigation
end

local function isValidPromptEntry(data): boolean -- 1 equivalent call inferred from this helper
	return data ~= nil
		and data.config ~= nil
		and data.identifier ~= nil
		and data.robloxComponentType ~= nil
		and data.title ~= nil
end

local function checkForPrompts(p)
	local dispatch = useDispatch()
	local modalSignalStore = useModalSignalStore()
	local signalState = useSignalState(modalSignalStore.getMetadataGetter(EntryPoint.HomepageLaunch))
	local signalState2 = useSignalState(modalSignalStore.getHasShownGetter(EntryPoint.HomepageLaunch))
	local isFocused = p.isFocused

	local result = React.useMemo(function()
		return {
			entryPoint = PromptsEntryPoint.HomepageLaunch,
			surfaceKey = "HomepagePrompts",
			configKey = "HomepagePrompts",
			clearOnEmptyResponse = true,
			allowNoConfigsBuilt = if FFlagSduiAllowNoConfigsBuilt then true else nil,
			loadTimer = SduiLoadTimer.createLoadTimer("HomepagePrompts"),
			clientAttributes = nil,
			replaceOnFetch = nil,
			promptStyles = nil,
		}
	end, {})

	React.useEffect(function()
		fetchPrompts(result)
	end, { result })

	local v
	local promptEntries
	if FFlagEnableHomepagePromptsForModalsAndBanners then
		promptEntries = usePromptEntries("HomepagePrompts", PromptStyle.Modal)
		v = promptEntries[1]
	else
		local callback = React.useCallback(function(p)
			local data = getSduiApiStore().getData("HomepagePrompts")
			local data2 = data.data(p)
			return data2 and data2.HomepagePrompts
		end, {})
		v = useSignalState(callback)
	end

	React.useEffect(function()
		if signalState2 then
			logPromptModalSkipped.logAll(
				logPromptModalSkipped.Reason.AlreadyShown,
				EntryPoint.HomepageLaunch,
				promptEntries or { v }
			)
			return
		end
		if signalState then
			logPromptModalSkipped.logAll(
				logPromptModalSkipped.Reason.LegacyMetadata,
				EntryPoint.HomepageLaunch,
				promptEntries or { v }
			)
			return
		end
		if not isFocused then
			logPromptModalSkipped.logAll(
				logPromptModalSkipped.Reason.NotFocused,
				EntryPoint.HomepageLaunch,
				promptEntries or { v }
			)
			return
		end
		if not isValidPromptEntry(v) then -- inferred equivalent call
			if v ~= nil then
				logPromptModalSkipped.log(
					logPromptModalSkipped.Reason.IncompleteEntry,
					EntryPoint.HomepageLaunch,
					v
				)
			end
			return
		end

		modalSignalStore.setHasShown(EntryPoint.HomepageLaunch, true)
		logPromptModalSkipped.markShown(EntryPoint.HomepageLaunch, v)
		dispatch(SetCentralOverlay(CentralOverlayType.SduiPromptModal, {
			configKey = "HomepagePrompts",
			appPage = AppPage.Home,
			modalId = v.identifier,
			modalType = if FFlagPromptsImpressionUsesTitle then v.title else v.robloxComponentType,
		}))
	end, { signalState2, signalState, isFocused, dispatch, modalSignalStore, v, promptEntries })

	return nil
end

if FFlagSignalsNavP3hMisc then
	return withNavigationFocusIgnoringNavigation(checkForPrompts)
end

checkForPrompts = RoactNavigation.withNavigationFocus(checkForPrompts)

return React.memo(checkForPrompts)