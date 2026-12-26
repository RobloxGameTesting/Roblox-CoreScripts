local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local getSduiApiStore = require(parent.SduiSharedUtilities).getSduiApiStore
local FriendRecommendations = require(parent.DataHydration.FriendsRecommendations).FriendRecommendations

local getSeededPymkConfigKey = require(script.Parent.getSeededPymkConfigKey)

local FFlagSduiReleaseSearchResultsPageState = require(parent.SharedFlags).FFlagSduiReleaseSearchResultsPageState

local function clearSeededPymkRow(a: string, b: string)
	local seededPymkConfigKey = getSeededPymkConfigKey(a, b)
	FriendRecommendations.disposeStore(seededPymkConfigKey)
	if FFlagSduiReleaseSearchResultsPageState then
		getSduiApiStore().releaseConfigKey(seededPymkConfigKey)
	end
end

return clearSeededPymkRow