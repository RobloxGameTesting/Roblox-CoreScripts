local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local FFlagSignalsNavP3hMisc = require(parent.SharedFlags).FFlagSignalsNavP3hMisc

local getLegacyNavigationStore =
	if FFlagSignalsNavP3hMisc then require(parent.NavigationRodux).GetLegacyNavigationStore else nil

local isNavigationAvailable =
	if FFlagSignalsNavP3hMisc then require(parent.RobloxAppNavigation).isNavigationAvailable else nil

local function isChatVisible(p): boolean -- 1 equivalent call inferred from this helper
	if not isNavigationAvailable() then
		return true
	end
	return getLegacyNavigationStore(false).getCurrentPageName(p) == AppPage.Chat
end

local function getIsChatVisibleNow()
	return isChatVisible(false) -- inferred equivalent call
end

return {
	getIsChatVisibleNow = getIsChatVisibleNow,
	isChatVisible = isChatVisible,
}