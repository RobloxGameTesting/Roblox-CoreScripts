local dict = {}

local function createListener(id, callback) -- 1 equivalent call inferred from this helper
	return {
		id = id,
		callback = callback,
	}
end

local EventHub = {}

function EventHub:addEventListener(key, id, callback)
	if dict[key] == nil then
		dict[key] = {}
	end

	table.insert(dict[key], createListener(id, callback)) -- inferred equivalent call
end

function EventHub:removeEventListener(key, id)
	if dict[key] == nil then return end

	for index, v in ipairs(dict[key]) do
		if v ~= nil and v.id == id then
			table.remove(dict[key], index)
		end
	end
end

function EventHub:removeCallbackFromEvent(key, id, callback)
	if dict[key] == nil then return end

	for index, v in ipairs(dict[key]) do
		if v ~= nil and v.id == id and v.callback == callback then
			table.remove(dict[key], index)
			return
		end
	end
end

function EventHub:dispatchEvent(key, ...)
	if dict[key] == nil then
		return
	end

	for _, v in ipairs(dict[key]) do
		v.callback(...)
	end
end

EventHub.Notifications = {
	AuthenticationSuccess = "rbxNotificationAuthenticationSuccess",
	GameJoin = "rbxNotificationGameJoin",
	OpenGames = "rbxNotificationOpenGames",
	OpenGameDetail = "rbxNotificationOpenGameDetail",
	OpenGameGenre = "rbxNotificationOpenGameGenre",
	OpenBadgeScreen = "rbxNotificationOpenBadgeScreen",
	OpenSettingsScreen = "rbxNotificationOpenSettingsScreen",
	OpenSearchScreen = "rbxNotificationOpenSearchScreen",
	OpenStoreScreen = "rbxNotificationOpenStoreScreen",
	OpenAvatarEditorScreen = "rbxNotificationOpenAvatarEditorScreen",
	OpenAccountSettingsScreen = "rbxNotificationOpenAccountSettingsScreen",
	NavigateToEquippedAvatar = "rbxNotificationNavigateToEquippedAvatar",
	NavigateToRobuxScreen = "rbxNotificationNavigateToRobuxScreen",
	RobuxCatalogPurchaseInitiated = "rbxRobuxCatalogPurchaseInitiated",
	DonnedDifferentPackage = "rbxDonnedDifferentPackage",
	VotedOnPlace = "rbxVotedOnPlace",
	AvatarEquipBegin = "rbxAvatarEquipBegin",
	DonnedDifferentOutfit = "rbxDonnedDifferentOutfit",
	AvatarEquipSuccess = "rbxAvatarEquipSuccess",
	AvatarPurchaseBegin = "rbxAvatarPurchaseBegin",
	AvatarPurchaseSuccess = "rbxAvatarPurchaseSuccess",
	FavoriteToggle = "rbxFavoriteToggle",
	PlayedGamesChanged = "rbxPlayedGamesChanged",
	UnlockedUGC = "rbxNotificationUnlockedUGC",
	SetGamesHints = "rbxNotificationSetGamesHints",
	CharacterEquipped = "CharacterEquipped",
	CharacterUpdated = "CharacterUpdated",
	HardwareBundleGranted = "HardwareBundleGranted",
}

return EventHub