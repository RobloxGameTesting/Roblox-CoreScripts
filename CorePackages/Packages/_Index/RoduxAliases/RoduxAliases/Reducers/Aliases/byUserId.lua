local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)
local llama = require(parent2.llama)

local actions = parent.Actions
local AliasUpdated = require(actions.AliasUpdated)
local AliasRemoved = require(actions.AliasRemoved)
local ReceivedCanShowUserAlias = require(actions.ReceivedCanShowUserAlias)

local RoduxAliasesTypes = require(parent.RoduxAliasesTypes)

local function addUserIdsToState(a, b) -- 1 equivalent call inferred from this helper
	return llama.Dictionary.join(a, b)
end

local function addUsersIdsToInternalState(p, p2)
	local INTERNAL_HIDDEN_DATA = p._INTERNAL_HIDDEN_DATA
	local userIdsToState = addUserIdsToState(INTERNAL_HIDDEN_DATA, p2) -- inferred equivalent call

	return llama.Dictionary.join(p, { _INTERNAL_HIDDEN_DATA = userIdsToState })
end

local v = { ShowUserAlias = true }

return function(p)
	local aliasNetworking = p.aliasNetworking

	return Rodux.createReducer(v, {
		[AliasUpdated.name] = function(p, p2)
			assert(type(p2.payload.userId) == "string", "Expected userId to be a string")
			assert(type(p2.payload.newAlias) == "string", "Expected newAlias to be a string")

			local newAliasByUserId = {}
			newAliasByUserId[p2.payload.userId] = p2.payload.newAlias

			if p.ShowUserAlias or p.ShowUserAlias == nil then
				return addUserIdsToState(p, newAliasByUserId)
			end
			return addUsersIdsToInternalState(p, newAliasByUserId)
		end,

		[AliasRemoved.name] = function(p, p2)
			assert(type(p2.payload.userId) == "string", "Expected userId to be a string")

			local nonesByUserId = {}
			nonesByUserId[p2.payload.userId] = llama.None

			if p.ShowUserAlias or p.ShowUserAlias == nil then
				return addUserIdsToState(p, nonesByUserId)
			end
			return addUsersIdsToInternalState(p, nonesByUserId)
		end,

		[ReceivedCanShowUserAlias.name] = function(p, p2)
			assert(type(p2.payload.showUserAlias) == "boolean", "Expected showUserAlias to be a boolean")

			if p2.payload.showUserAlias == p.ShowUserAlias then
				return p
			end

			if p2.payload.showUserAlias then
				local join = llama.Dictionary.join
				local INTERNAL_HIDDEN_DATA = p._INTERNAL_HIDDEN_DATA or {}
				local v = {}
				v.ShowUserAlias = p2.payload.showUserAlias
				v._INTERNAL_HIDDEN_DATA = llama.None
				return join(INTERNAL_HIDDEN_DATA, v)
			end

			local v = {}
			v.ShowUserAlias = p2.payload.showUserAlias

			local join = llama.Dictionary.join
			local v2 = {}
			v2.ShowUserAlias = llama.None
			v2._INTERNAL_HIDDEN_DATA = llama.None
			v._INTERNAL_HIDDEN_DATA = join(p, v2)
			return v
		end,

		[aliasNetworking.GetTagsFromUserIds.Succeeded.name] = function(p, p2)
			local targetUserTags = {}
			for _, v in ipairs(p2.responseBody) do
				local targetUserId = tostring(v.targetUserId)
				targetUserTags[targetUserId] = v.targetUserTag
			end

			if p.ShowUserAlias or p.ShowUserAlias == nil then
				return addUserIdsToState(p, targetUserTags)
			end
			return addUsersIdsToInternalState(p, targetUserTags)
		end,

		[aliasNetworking.SetUserTag.Succeeded.name] = function(p, p2)
			local userTag = p2.postBody.userTag
			local targetUserId = p2.postBody.targetUserId

			return llama.Dictionary.join(p, { [tostring(targetUserId)] = userTag })
		end,
	})
end