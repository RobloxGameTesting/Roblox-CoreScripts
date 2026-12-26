local types = require(script.Parent.Parent.types)
local historyPageUtils = require(script.Parent.historyPageUtils)

local constants = require(script.Parent.constants)

local function createSessionHistoryCache(p: number?)
	local v = p or constants.getMaxCachedSessionHistories()
	local dict = {}
	local keys = {}

	local function removeFromOrder(key: string)
		for index, key2 in keys do
			if key2 == key then
				table.remove(keys, index)
				return
			end
		end
	end

	local function touch(key: string) -- 2 equivalent calls inferred from this helper
		removeFromOrder(key)
		table.insert(keys, key)
	end

	local function evictOldest() -- 1 equivalent call inferred from this helper
		local key = keys[1]
		if key == nil then
			return
		end
		table.remove(keys, 1)
		dict[key] = nil
	end

	local function save(key: string, data)
		dict[key] = {
			loadedBySequenceId = historyPageUtils.cloneHistoryBySequenceId(data.loadedBySequenceId),
			overlayBySequenceId = historyPageUtils.cloneHistoryBySequenceId(data.overlayBySequenceId),
			hasLoadedHistory = data.hasLoadedHistory,
			nextHistoryPageToken = data.nextHistoryPageToken,
			latestObservedHistorySequenceId = data.latestObservedHistorySequenceId,
			pendingUserMessage = data.pendingUserMessage,
		}
		touch(key) -- inferred equivalent call

		while #keys > v do
			evictOldest() -- inferred equivalent call
		end
	end

	local function restore(key: string)
		local entry = dict[key]
		if entry == nil then
			return nil
		end
		touch(key) -- inferred equivalent call
		return {
			loadedBySequenceId = historyPageUtils.cloneHistoryBySequenceId(entry.loadedBySequenceId),
			overlayBySequenceId = historyPageUtils.cloneHistoryBySequenceId(entry.overlayBySequenceId),
			hasLoadedHistory = entry.hasLoadedHistory,
			nextHistoryPageToken = entry.nextHistoryPageToken,
			latestObservedHistorySequenceId = entry.latestObservedHistorySequenceId,
			pendingUserMessage = entry.pendingUserMessage,
		}
	end

	return {
		save = save,
		restore = restore,
	}
end

return { createSessionHistoryCache = createSessionHistoryCache }