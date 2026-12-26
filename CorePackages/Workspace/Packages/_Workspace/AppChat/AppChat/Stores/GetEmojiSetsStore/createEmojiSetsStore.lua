local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local Reactions = require(parent.Reactions)
local Signals = require(parent.Signals)

local result = require(AppChat.Logger):new(script.Name)
local Constants = require(script.Parent.Constants)
local decodeEmojiSets = require(script.Parent.decodeEmojiSets)
local emojiSetsFallback = require(script.Parent.emojiSetsFallback)
local fetchEmojiSets = require(script.Parent.Requests.fetchEmojiSets)

local function indexEmojis(items)
	local v = {
		reactionTypeByEmoteId = {},
		emoteIdByReactionType = {},
	}
	for _, item in items do
		local reactionTypeFromEmojiName = Reactions.Utils.reactionTypeFromEmojiName(item.name)
		if reactionTypeFromEmojiName ~= nil then
			v.reactionTypeByEmoteId[item.id] = reactionTypeFromEmojiName
			v.emoteIdByReactionType[reactionTypeFromEmojiName] = item.id
		end
	end
	return v
end

local indexEmojis2 = indexEmojis(emojiSetsFallback)

local function createEmojiSetsStore(options)
	local options2 = options or {}
	local dataCache = DataHydration.createDataCache()
	local dataResolver = DataHydration.createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,
		logError = function(p)
			local text
			if type(p) == "table" then
				text = `{p.responseCode} {p.errorMessage}`
			else
				text = tostring(p)
			end
			result:warning(`Error resolving emoji sets: {text}`)
		end,
		fetchFn = function(_: string)
			return HttpClient.asPromise(fetchEmojiSets(options2.network)):andThen(function(items)
				local indexEmojis3 = indexEmojis(items)

				for _, v in Constants.PICKER_REACTION_ORDER do
					if indexEmojis3.emoteIdByReactionType[v] == nil then
						return Promise.reject(
							`get-emoji-sets has no emote for {v} in the reaction picker list`
						)
					end
				end
				return indexEmojis3
			end)
		end,
	})

	local function getEmojiSets(p) -- 2 equivalent calls inferred from this helper
		return dataResolver.getCachedItem("emoji-sets").data(p) or indexEmojis2
	end

	local function getReactionType(key: string, p)
		return getEmojiSets(p).reactionTypeByEmoteId[key] -- inferred equivalent call
	end

	local function getEmoteId(key, p)
		return getEmojiSets(p).emoteIdByReactionType[key] -- inferred equivalent call
	end

	return {
		getAndFetchEmojiSets = function()
			dataResolver.getAndFetchItem("emoji-sets")
		end,
		getReactionType = getReactionType,
		getEmoteId = getEmoteId,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createEmojiSetsStore