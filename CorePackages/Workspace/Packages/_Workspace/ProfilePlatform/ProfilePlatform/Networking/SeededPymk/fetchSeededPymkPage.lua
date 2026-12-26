local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local FriendRecommendations = require(parent.DataHydration.FriendsRecommendations).FriendRecommendations
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url

local getSeededPymkConfigKey = require(script.Parent.getSeededPymkConfigKey)

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "friend-recommendations/v1/seeded-recommendations",
	query = { seedUserId = "{seedUserId}" },
})
local function fetchSeededPymkPage(p: string, seedUserId: string, surfaceKey: string)
	local seededPymkConfigKey = getSeededPymkConfigKey(p, seedUserId)

	local ServiceContractsProto = require(parent.ServiceContractsProto)

	local seeded_recommendations_page = ServiceContractsProto.apppageplatform.friendrecommendations.seeded_recommendations_page

	local loadTimer = SduiLoadTimer.createLoadTimer("SeededPymk")

	return getSduiApiStore().fetchIfNeeded({
		responseType = SduiResponseType.ProtobufJson,
		url = urlBuilder({ seedUserId = seedUserId }),
		surfaceKey = surfaceKey,
		configKey = seededPymkConfigKey,
		loadTimer = loadTimer,
		apiProto = seeded_recommendations_page.SeededRecommendationsResponse,
		allowNoConfigsBuilt = true,
		clearOnEmptyResponse = true,
		replaceOnFetch = true,

		onSuccess = function(_, p)
			local store = FriendRecommendations.getStore(seededPymkConfigKey)
			local hydration_data = if p then p.hydration_data else nil
			local friend_recommendation = if hydration_data then hydration_data.friend_recommendation else nil
			store.replaceFriendRecommendations(
				if friend_recommendation then FriendRecommendations.mapFromProto(friend_recommendation) else {}
			)
			loadTimer.logRefreshComplete()
		end,
	})
end

return fetchSeededPymkPage