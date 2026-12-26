local unpackContent = require(script.Parent.Parent.ContentKinds.unpackContent)
local SystemContentModel = require(script.Parent.Parent.ContentKinds.System.SystemContentModel)
local projectMessageEnvelope = require(script.Parent.projectMessageEnvelope)
local getReplyPreview = require(script.Parent.Reply.getReplyPreview)

local isSystemMessage = SystemContentModel.isSystemMessage

local function sameSender(a, b): boolean -- 1 equivalent call inferred from this helper
	local author = a.author
	local author2 = b.author
	if author == nil or author2 == nil then
		return false
	end
	return author.userId == author2.userId
end

local function getGroupBreakReason(p, p2, p3, p4: number, p5: number?, p6: number?): string?
	if
		p6 ~= nil
		and p2 ~= nil
		and not isSystemMessage(p3)
		and p6 <= p3.sentAtUnixMilliseconds - p2.sentAtUnixMilliseconds
	then
		return "time"
	end
	if isSystemMessage(p) or isSystemMessage(p3) then
		return "system"
	elseif not sameSender(p, p3) then -- inferred equivalent call
		return "sender"
	end

	if getReplyPreview.getReplyText(p3) ~= nil then
		return "reply"
	end
	if p5 ~= nil and p4 >= p5 then
		return "count"
	end
	return nil
end

local function hasRenderableContent(item): boolean -- 1 equivalent call inferred from this helper
	local contents = item.contents
	if type(contents) ~= "table" then
		return false
	end
	for _, content in contents do
		if unpackContent(content) ~= nil then
			return true
		end
	end
	return false
end

local function orderedMessages(items)
	local result = {}
	for _, item in items do
		if type(item) == "table" and hasRenderableContent(item) then -- inferred equivalent call
			table.insert(result, item)
		end
	end
	table.sort(result, function(a, b): boolean
		if a.sentAtUnixMilliseconds == b.sentAtUnixMilliseconds then
			return a.id < b.id
		end
		return a.sentAtUnixMilliseconds < b.sentAtUnixMilliseconds
	end)
	return result
end

local function indexPrevious(items) -- 2 equivalent calls inferred from this helper
	local result = {}
	if items == nil then
		return result
	end
	for _, item in items do
		result[item.id] = item
	end
	return result
end

local function messageRow(byId, message, isFirst: boolean, isLast: boolean)
	local entry = byId[message.id]
	if
		entry ~= nil
		and entry.kind == "message"
		and entry.message == message
		and entry.groupPosition.isFirst == isFirst
		and entry.groupPosition.isLast == isLast
	then
		return entry
	end

	return {
		kind = "message",
		id = message.id,
		message = message,
		groupPosition = {
			isFirst = isFirst,
			isLast = isLast,
		},
	}
end

local function systemRow(byId, message) -- 1 equivalent call inferred from this helper
	local entry = byId[message.id]
	if entry ~= nil and entry.kind == "system" and entry.message == message then
		return entry
	end
	return {
		kind = "system",
		id = message.id,
		message = message,
	}
end

local function appendRows(list, result, message, isFirst: boolean, isLast: boolean) -- 2 equivalent calls inferred from this helper
	if isSystemMessage(message) then
		table.insert(list, systemRow(result, message)) -- inferred equivalent call
		return
	end
	table.insert(list, messageRow(result, message, isFirst, isLast))
end

local function timestampRow(result, p, p2)
	local id = `timestamp:{p.id}`
	local sentAtUnixMilliseconds = if p2 ~= nil then p2.sentAtUnixMilliseconds else nil
	local entry = result[id]
	if
		entry ~= nil
		and entry.kind == "timestamp"
		and entry.displayUnixMilliseconds == p.sentAtUnixMilliseconds
		and entry.referenceUnixMilliseconds == sentAtUnixMilliseconds
	then
		return entry
	end

	return {
		kind = "timestamp",
		id = id,
		displayUnixMilliseconds = p.sentAtUnixMilliseconds,
		referenceUnixMilliseconds = sentAtUnixMilliseconds,
	}
end

local function finish(list, list2) -- 2 equivalent calls inferred from this helper
	if list == nil or #list ~= #list2 then
		return list2
	end
	for k, item in list2 do
		if list[k] ~= item then
			return list2
		end
	end
	return list
end

local function ungroupedRows(items, p)
	local result = orderedMessages(items)
	local result2 = indexPrevious(p) -- inferred equivalent call

	local list = {}
	for _, message in result do
		appendRows(list, result2, message, true, true) -- inferred equivalent call
	end
	return finish(p, list) -- inferred equivalent call
end

local function groupMessages(items, p: number?, p2: number?, p3, p4)
	local flag = p4 == nil or p4.shouldInsertTimestampRows ~= false
	local result = orderedMessages(items)
	local result2 = indexPrevious(p3) -- inferred equivalent call
	local list = {}
	local lastIndex = 1

	local function appendGroup(x: number)
		local v = x - lastIndex + 1
		for i = 0, v - 1 do
			appendRows(list, result2, result[lastIndex + i], i == 0, i == v - 1) -- inferred equivalent call
		end
	end

	local function appendTimestamp(a, b) -- 1 equivalent call inferred from this helper
		table.insert(list, timestampRow(result2, a, b))
	end

	local v
	if #result > 0 and not isSystemMessage(result[1]) then
		v = result[1]
	end

	for i = 2, #result do
		local entry = result[i]
		local difference = i - lastIndex

		local groupBreakReason = getGroupBreakReason(result[i - 1], v, entry, difference, p, p2)
		if groupBreakReason ~= nil then
			appendGroup(i - 1)
			if groupBreakReason == "time" and flag then
				appendTimestamp(entry, v) -- inferred equivalent call
			end
			lastIndex = i
		end
		if not isSystemMessage(entry) then
			v = entry
		end
	end
	if #result > 0 then
		appendGroup(#result)
	end
	return finish(p3, list) -- inferred equivalent call
end

return {
	groupMessages = groupMessages,
	ungroupedRows = ungroupedRows,
}