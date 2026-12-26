local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local SocialCommon = require(parent.SocialCommon)

local Enums = require(SocialCarousel.Common.Enums)
local tileVisibility = require(script.Parent.tileVisibility)

local PresenceTypes = SocialCommon.Enums.PresenceTypes
local Tile = Enums.Tile

local function loopKey(a: string, b: string): string -- 3 equivalent calls inferred from this helper
	return a .. "\0" .. b
end

local function loopsLeft(id: string, lastLocation: string, loopsRemaining) -- 1 equivalent call inferred from this helper
	if loopsRemaining == nil then
		return 2
	end
	local entry = loopsRemaining[loopKey(id, lastLocation)] -- inferred equivalent call
	if entry == nil then
		return 2
	end
	return entry
end

local function recordFinishedLoop(dict, p: string, p2: string)
	local key = loopKey(p, p2) -- inferred equivalent call
	local v = dict[key]
	if v == nil then
		v = 2
	end
	dict[key] = v - 1
end

local function storedLoopKeys(items, id: string)
	local text = id .. "\0"
	local texts = {}
	for text2 in items do
		if string.sub(text2, 1, #text) == text then
			table.insert(texts, text2)
		end
	end
	return texts
end

local function reconcileFriendPresence(items, id: string, kind: string?)
	local texts = storedLoopKeys(items, id)
	if kind == nil or kind == "" then
		for _, text in texts do
			items[text] = nil
		end
		return
	end
	local result = loopKey(id, kind) -- inferred equivalent call
	local flag = items[result] ~= nil
	for _, text in texts do
		if text ~= result then
			items[text] = nil
		end
	end
	if not flag then
		items[result] = 2
	end
end

local function inGameLocation(item) -- 1 equivalent call inferred from this helper
	if item.tileType ~= Tile.Friend then
		return nil
	end
	local presence = item.presence
	if presence == nil or presence.userPresenceType ~= PresenceTypes.InGame then
		return nil
	end
	local lastLocation = presence.lastLocation
	if lastLocation == nil or lastLocation == "" then
		return nil
	end
	return lastLocation
end

local function friendIdFromLoopKey(text: string): string? -- 1 equivalent call inferred from this helper
	local start = string.find(text, "\0", 1, true)
	if start == nil then
		return nil
	end
	return string.sub(text, 1, start - 1)
end

local function reconcilePresence(items, list)
	local idSet = {}
	for _, item in ipairs(list) do
		if item.tileType == Tile.Friend then
			idSet[item.id] = true
			reconcileFriendPresence(items, item.id, inGameLocation(item)) -- inferred equivalent call
		end
	end

	local keys = {}
	for key in items do
		local result = friendIdFromLoopKey(key) -- inferred equivalent call
		if result ~= nil and idSet[result] ~= true then
			table.insert(keys, key)
		end
	end
	for _, key in keys do
		items[key] = nil
	end
end

local function isHoverEligible(data): boolean -- 1 equivalent call inferred from this helper
	if data.tileType ~= Tile.Friend then
		return false
	end

	local presence = data.presence
	if presence == nil or presence.userPresenceType ~= PresenceTypes.InGame then
		return false
	end

	local lastLocation = presence.lastLocation
	if lastLocation == nil or lastLocation == "" or data.subtitle ~= lastLocation then
		return false
	end

	return true
end

local function isEligible(item, p: number, data)
	if not isHoverEligible(item) then -- inferred equivalent call
		return false
	end

	local presence = item.presence
	local lastLocation = if presence ~= nil then presence.lastLocation else nil
	if lastLocation == nil or loopsLeft(item.id, lastLocation, data.loopsRemaining) <= 0 then -- inferred equivalent call
		return false
	end

	return tileVisibility.isAtLeast70PercentVisible(p, data.canvasX, data.containerWidth, data.tileWidth, data.gap)
end

local function scanRow(list, data, id: string?)
	local result = {}
	local foundIndex
	if data.interacting or data.reducedMotion then
		return result, nil
	end

	for i, item in ipairs(list) do
		if id ~= nil and foundIndex == nil and item.id == id then
			foundIndex = i
		end
		if isEligible(item, i, data) then
			table.insert(result, i)
		end
	end
	return result, foundIndex
end

local function leadingIndex(list, direction) -- 2 equivalent calls inferred from this helper
	local len = #list
	if len == 0 then
		return nil
	end

	if direction == Enum.TextDirection.RightToLeft then
		return list[len]
	end
	return list[1]
end

local function nextIndex(list, value: number?, direction)
	local len = #list
	if len == 0 then
		return nil
	end

	if value == nil then
		return leadingIndex(list, direction) -- inferred equivalent call
	elseif direction == Enum.TextDirection.RightToLeft then
		for i = len, 1, -1 do
			local item = list[i]
			if item < value then
				return item
			end
		end
		return list[len]
	end

	for _, item in ipairs(list) do
		if item > value then
			return item
		end
	end
	return list[1]
end

local function leadingEligible(list, data) -- 1 equivalent call inferred from this helper
	local leadingIndex2 = leadingIndex(scanRow(list, data, nil), data.direction) -- inferred equivalent call

	return if leadingIndex2 ~= nil then list[leadingIndex2].id else nil
end

local function resolveActiveTileId(list, data, id: string?)
	if id ~= nil then
		local result, foundIndex = scanRow(list, data, id)
		if foundIndex ~= nil and table.find(result, foundIndex) ~= nil then
			return id
		end
	end

	return leadingEligible(list, data) -- inferred equivalent call
end

local function nextEligibleAfter(list, id: string, data)
	local result, foundIndex = scanRow(list, data, id)
	local index = nextIndex(result, foundIndex, data.direction)

	if index == nil then
		return nil
	end
	return list[index].id
end

return {
	DEFAULT_LOOPS = 2,
	loopKey = loopKey,
	recordFinishedLoop = recordFinishedLoop,
	reconcileFriendPresence = reconcileFriendPresence,
	reconcilePresence = reconcilePresence,
	isHoverEligible = isHoverEligible,
	leadingEligible = leadingEligible,
	resolveActiveTileId = resolveActiveTileId,
	nextEligibleAfter = nextEligibleAfter,
}