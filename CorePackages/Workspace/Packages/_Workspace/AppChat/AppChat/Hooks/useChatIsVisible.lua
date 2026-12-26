local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local Selectors = require(parent.NavigationRodux).Selectors
local SharedFlags = require(parent.SharedFlags)
local FFlagUseNavigationSelectors = SharedFlags.FFlagUseNavigationSelectors
local FFlagSignalsNavP3hMisc = SharedFlags.FFlagSignalsNavP3hMisc
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local useSignalState = require(parent.SignalsReact).useSignalState
local React = require(parent.React)
local Signals = require(parent.Signals)

local getLegacyNavigationStore =
	if FFlagSignalsNavP3hMisc then require(parent.NavigationRodux).GetLegacyNavigationStore else nil

local isNavigationAvailable =
	if FFlagSignalsNavP3hMisc then require(parent.RobloxAppNavigation).isNavigationAvailable else nil

return function()
	if FFlagSignalsNavP3hMisc then
		local legacyNavigationStore = getLegacyNavigationStore(false)
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p): boolean
				if not isNavigationAvailable() then
					return true
				end
				return legacyNavigationStore.getCurrentPageName(p) == AppPage.Chat
			end)
		end, {})
		return useSignalState(computed)
	end
	return useSelector(function(p): boolean
		if not p.Navigation then
			return true
		end
		if FFlagUseNavigationSelectors then
			return Selectors.selectCurrentPageName(p) == AppPage.Chat
		end
		local history = p.Navigation.history
		if not history then
			return false
		end
		local entry = history[#history]
		local name = entry[#entry] and entry[#entry].name
		return name == AppPage.Chat
	end)
end