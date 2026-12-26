local RoduxFriends = script:FindFirstAncestor("RoduxFriends")
local parent = RoduxFriends.Parent
local mockId = require(script.Parent.mockId)
local roduxFriendsTypes = require(script.Parent.Parent.roduxFriendsTypes)
local llama = require(parent.llama)
local RecommendationContextType = require(RoduxFriends.Enums.RecommendationContextType)

local Recommendation = {}

function Recommendation.new(options)
	assert(Recommendation.isValid(options))

	Recommendation.__index = Recommendation

	local self = {
		id = options.id,
		entityId = options.entityId,
		rank = options.rank,
		contextType = options.contextType,
		mutualFriendsList = options.mutualFriendsList,
		mutualFriendsCount = options.mutualFriendsCount,
		thumbnailEntities = options.thumbnailEntities,
		entityDisplayName = options.entityDisplayName,
	}

	setmetatable(self, Recommendation)

	return self
end

function Recommendation.mock(p)
	local v = { id = mockId(), contextType = RecommendationContextType.MutualFriends }
	local joined = llama.Dictionary.join(v, p)

	local recommendation = Recommendation.new({
		id = joined.id,
		mutualFriendsList = joined.mutualFriendsList,
		rank = joined.rank or tonumber(joined.id),
		contextType = joined.contextType,
		mutualFriendsCount = if joined.mutualFriendsCount
			then joined.mutualFriendsCount
			else joined.mutualFriendsList and #joined.mutualFriendsList or 0,
	})

	return recommendation
end

function Recommendation:isValid(): (boolean, string)
	if not self then
		return false, "Expected recommendation information to be given"
	elseif not self.id then
		return false, "Expected user's id to be given"
	elseif not self.rank then
		return false, "Expected user's rank to be given"
	elseif not self.contextType or not RecommendationContextType.isEnumValue(self.contextType) then
		return false, "Expected contextType to be given"
	end

	if self.mutualFriendsList and type(self.mutualFriendsList) ~= "table" then
		return false, "mutualFriendList must be a table of strings"
	end

	if self.mutualFriendsCount and type(self.mutualFriendsCount) ~= "number" then
		return false, "mutualFriendsCount must be a number"
	end

	if self.contextType == RecommendationContextType.Contacts and not self.entityId then
		return false, "entity Id must be given for Contacts recommendation type"
	end

	return true, "Valid Recommendation"
end

function Recommendation:isEqual(b)
	return self.id == b.id
		and llama.List.equals(self.mutualFriendsList, b.mutualFriendsList)
		and self.rank == b.rank
		and self.contextType == b.contextType
		and self.mutualFriendsCount == b.mutualFriendsCount
end

function Recommendation:format()
	local contextType
	if self.contextType then
		contextType = RecommendationContextType.fromRawValue(self.contextType) or RecommendationContextType.None
	else
		contextType = RecommendationContextType.None
	end

	local mutualFriendsCount
	if self.mutualFriendsCount then
		mutualFriendsCount = self.mutualFriendsCount
	elseif self.mutualFriendsList then
		mutualFriendsCount = #self.mutualFriendsList
	else
		mutualFriendsCount = 0
	end

	local contactId2 = if self.contactId ~= "" then self.contactId else nil

	local displayName = if contextType == RecommendationContextType.Contacts then self.displayName else nil

	return Recommendation.new(llama.Dictionary.join(self, {
		id = self.id,
		entityId = contactId2,
		contextType = contextType,
		mutualFriendsCount = mutualFriendsCount,
		contactId = contactId,
		thumbnailEntities = self.thumbnailEntities,
		entityDisplayName = displayName,
	}))
end

return Recommendation