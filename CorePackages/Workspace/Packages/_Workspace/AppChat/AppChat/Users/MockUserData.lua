local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)
local Cryo = require(parent.Cryo)
local RoduxPresence = require(AppChat.Http.RoduxPresence)
local PresenceType = RoduxPresence.Enums.PresenceType

local users = {
	["1"] = {
		id = "1",
		username = "username1",
		displayName = "displayName1",
		combinedName = "combinedName1",
		alias = "alias1",
		presenceType = PresenceType.Online,
		presenceText = "Online",
		lastLocation = "TestLocation",
	},
	["2"] = {
		id = "2",
		username = "username2",
		displayName = "displayName2",
		combinedName = "combinedName2",
		alias = "alias2",
		presenceType = PresenceType.InGame,
		presenceText = "Studio - Testing",
		lastLocation = "Studio - Testing",
	},
	["3"] = {
		id = "3",
		username = "username3",
		displayName = "displayName3",
		combinedName = "combinedName3",
		alias = "alias3",
		presenceType = PresenceType.Offline,
		presenceText = "Offline",
		lastLocation = nil,
	},
	["4"] = {
		id = "4",
		username = "username4",
		displayName = "displayName4",
		combinedName = "combinedName4",
		alias = "alias4",
		presenceType = PresenceType.Online,
		presenceText = "Online",
		lastLocation = "TestLocation",
	},
	["1989"] = {
		id = "1989",
		username = "username",
		displayName = "Test Display Name",
		combinedName = "Test Primary Name",
		alias = "Test Primary Name",
		presenceType = PresenceType.Online,
		presenceText = "Online",
		lastLocation = "TestLocation",
	},
	["1969"] = {
		id = "1969",
		username = "username",
		displayName = "ClementOrange",
		combinedName = "OrangeClement",
		alias = "OrangeClement",
		presenceType = PresenceType.InGame,
		presenceText = "Studio - Testing",
		lastLocation = "Studio - Testing",
	},
	["1949"] = {
		id = "1949",
		username = "username",
		displayName = "PineAzure",
		combinedName = "AzurePine",
		alias = "AzurePine",
		presenceType = PresenceType.Offline,
		presenceText = "Offline",
		lastLocation = nil,
	},
	["422502"] = {
		id = "422502",
		username = "username",
		displayName = "TestUserB",
		combinedName = "TestUserB",
		alias = "(alias)",
		presenceType = PresenceType.InGame,
		presenceText = "Studio - Testing",
		lastLocation = "Studio - Testing",
	},
}

function createMockUserProfile(user)
	local createSignal = Signals.createSignal

	local signal = createSignal(user.username or "")
	local signal2 = createSignal(user.displayName or "")
	local signal3 = createSignal(user.combinedName or "")
	local signal4 = createSignal(user.combinedName or "")
	local signal5 = createSignal(user.combinedName or "")
	local signal6 = createSignal(user.alias or "")
	local signal7 = createSignal("")

	return {
		userId = user.id,
		names = {
			getUsername = signal,
			getDisplayName = signal2,
			getCombinedName = signal3,
			getInExperienceCombinedName = signal4,
			getPlatformName = signal5,
			getAlias = signal6,
		},
		getPlatformProfileId = signal7,
	}
end

function createMockUserProfileStore()
	local dict = {}

	for k, user in pairs(users) do
		dict[k] = createMockUserProfile(user)
	end

	local function fetchNamesByUserIds(p)
		local filteredMap = Cryo.List.filterMap(p, function(key)
			local v = dict[key]
			if not v and users[key] then
				v = createMockUserProfile(users[key])
				dict[key] = v
			end
			return v
		end)

		local v = {
			status = "success",
			data = filteredMap,
		}

		local createSignal = Signals.createSignal
		return createSignal(v)
	end

	return {
		fetchNamesByUserIds = fetchNamesByUserIds,
		invalidateCachedNamesForUserIds = function() end,
	}
end

function useMockProfileNames(items)
	local namesByUserId = {}
	local flag = false
	for _, item in items do
		local user = users[tostring(item)]
		if user then
			namesByUserId[user.id] = {
				combinedName = user.combinedName,
				username = user.username,
			}
		else
			flag = true
		end
	end

	return {
		status = flag and "Failed" or "Ready",
		namesByUserId = namesByUserId,
	}
end

function createMockPresenceData()
	local mockPresenceData = {}

	for k, user in pairs(users) do
		mockPresenceData[k] = {
			userPresenceType = user.presenceType,
			lastLocation = user.lastLocation,
		}
	end

	return mockPresenceData
end

function createMockApolloProfiles()
	local mockApolloProfiles = {}

	for k, user in pairs(users) do
		mockApolloProfiles[k] = {
			combinedName = user.combinedName,
			alias = user.alias,
			displayName = user.displayName,
			username = user.username,
			platformName = user.combinedName,
		}
	end

	return mockApolloProfiles
end

function getUserProfilesFetchData()
	return Cryo.List.map(users, function(user)
		return user
	end)
end

return {
	USERS = users,
	createMockUserProfile = createMockUserProfile,
	createMockUserProfileStore = createMockUserProfileStore,
	useMockProfileNames = useMockProfileNames,
	createMockPresenceData = createMockPresenceData,
	createMockApolloProfiles = createMockApolloProfiles,
	getUserProfilesFetchData = getUserProfilesFetchData,
}