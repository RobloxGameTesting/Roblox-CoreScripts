local types = require(script.Parent.Parent.types)

local function awaitRequestState(callback, timeout: number, callback2)
	while callback(false).status == "pending" do
		if os.clock() >= timeout or callback2 ~= nil and callback2() then
			return callback(false)
		end
		task.wait()
	end
	return callback(false)
end

local function awaitRequestStateCancelled(callback, timeout)
	while callback(false).status == "pending" and not timeout() do
		task.wait()
	end
	return callback(false)
end

local function getMaxHistorySequenceId(items)
	local maxSequenceId
	for _, item in items do
		local sequenceId = item.sequenceId
		if typeof(sequenceId) == "number" and (maxSequenceId == nil or sequenceId > maxSequenceId) then
			maxSequenceId = sequenceId
		end
	end
	return maxSequenceId
end

local function getSessionLoadHistory(p)
	local history = if p ~= nil then p.history else nil
	return if typeof(history) == "table" then history else {}
end

local function getNextHistoryPageToken(p)
	local nextHistoryPageToken = if p ~= nil then p.nextHistoryPageToken else nil
	return if typeof(nextHistoryPageToken) == "string" and nextHistoryPageToken ~= "" then nextHistoryPageToken else nil
end

local function collectSequenceIds(items)
	local sequenceIdSet = {}
	for _, item in items do
		local sequenceId = item.sequenceId
		if typeof(sequenceId) == "number" then
			sequenceIdSet[sequenceId] = true
		end
	end
	return sequenceIdSet
end

local function historyOverlapsSequenceIds(items, bySequenceId): boolean
	for _, item in items do
		local sequenceId = item.sequenceId
		if typeof(sequenceId) == "number" and bySequenceId[sequenceId] then
			return true
		end
	end
	return false
end

local function appendUniqueHistoryBySequenceId(list, items, bySequenceId)
	local count = 0
	for _, item in items do
		local sequenceId = item.sequenceId
		if typeof(sequenceId) ~= "number" or not bySequenceId[sequenceId] then
			if typeof(sequenceId) == "number" then
				bySequenceId[sequenceId] = true
			end
			table.insert(list, item)
			count += 1
		end
	end
	return count
end

local function cloneHistoryBySequenceId(p)
	return table.clone(p)
end

local function resolveNonNegativeNumber(value: number?, p: number): number?
	if typeof(value) == "number" and value >= 0 then
		return value
	end
	return p
end

local function resolvePositiveNumber(value: number?, p: number): number?
	if typeof(value) == "number" and value > 0 then
		return value
	end
	return p
end

return {
	awaitRequestState = awaitRequestState,
	awaitRequestStateCancelled = awaitRequestStateCancelled,
	getMaxHistorySequenceId = getMaxHistorySequenceId,
	getSessionLoadHistory = getSessionLoadHistory,
	getNextHistoryPageToken = getNextHistoryPageToken,
	collectSequenceIds = collectSequenceIds,
	historyOverlapsSequenceIds = historyOverlapsSequenceIds,
	appendUniqueHistoryBySequenceId = appendUniqueHistoryBySequenceId,
	cloneHistoryBySequenceId = cloneHistoryBySequenceId,
	resolveNonNegativeNumber = resolveNonNegativeNumber,
	resolvePositiveNumber = resolvePositiveNumber,
}