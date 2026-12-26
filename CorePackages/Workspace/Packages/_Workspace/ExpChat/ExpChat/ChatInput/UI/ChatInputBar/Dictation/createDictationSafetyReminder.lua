local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local SharedFlags = require(parent.SharedFlags)
local getFFlagExpChatProtectedChatInternalAPIs = SharedFlags.getFFlagExpChatProtectedChatInternalAPIs

local getTextAndTranslation = require(ExpChat.getTextAndTranslation)
local isFullyFilteredText = require(script.Parent.isFullyFilteredText)

local function getMessageText(p) -- 1 equivalent call inferred from this helper
	local messageText
	if getFFlagExpChatProtectedChatInternalAPIs() then
		messageText = p.TextInternal
	else
		messageText = p.Text
	end
	return messageText or ""
end

local function getDisplayedText(p) -- 1 equivalent call inferred from this helper
	local textAndTranslation = getTextAndTranslation(p)
	return textAndTranslation or ""
end

local function trim(text: string) -- 3 equivalent calls inferred from this helper
	return (string.gsub(text, "^%s*(.-)%s*$", "%1"))
end

local function createDictationSafetyReminder(p)
	local clock = p.clock or os.clock
	local flag = false
	local list = {}
	local valuesByKey = {}

	local function prune(at: number)
		for i = #list, 1, -1 do
			if at - list[i].at > 30 then
				table.remove(list, i)
			end
		end
		for k, value in valuesByKey do
			if at - value.at > 30 then
				valuesByKey[k] = nil
			end
		end
	end

	local function trackContinuousSend(text: string)
		if flag then
			return
		end
		local at = clock()
		prune(at)
		table.insert(list, { text = trim(text), at = at }) -- inferred equivalent call
	end

	local function onOutgoingMessage(p)
		if flag or #list == 0 then
			return
		end
		local text = trim(getMessageText(p)) -- inferred equivalent call

		for index, item in list do
			if item.text == text then
				table.remove(list, index)
				valuesByKey[p.MessageId] = item
				return
			end
		end
	end

	local function onIncomingMessage(p2)
		local value = valuesByKey[p2.MessageId]
		if value == nil then
			return
		end

		if p2.Status == Enum.TextChatMessageStatus.Sending then
			return
		end
		valuesByKey[p2.MessageId] = nil
		if flag or p2.Status ~= Enum.TextChatMessageStatus.Success then
			return
		end
		if isFullyFilteredText(value.text, trim(getDisplayedText(p2))) then -- inferred equivalent call
			flag = true
			table.clear(list)
			table.clear(valuesByKey)
			p.onTriggered()
		end
	end

	return {
		trackContinuousSend = trackContinuousSend,
		onOutgoingMessage = onOutgoingMessage,
		onIncomingMessage = onIncomingMessage,
	}
end

return createDictationSafetyReminder