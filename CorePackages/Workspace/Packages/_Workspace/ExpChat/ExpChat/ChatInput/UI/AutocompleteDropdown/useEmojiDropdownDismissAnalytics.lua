local HttpService = game:GetService("HttpService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)
local EmojiList = require(parent.EmojiList)
local ExpChatShared = require(parent.ExpChatShared)
local Constants = require(ExpChat.PresetChat.Constants)
local emojiUnicodeToId = require(ExpChat.PresetChat.emojiUnicodeToId)

local function useEmojiDropdownDismissAnalytics(flag: boolean, lastVisibleResults, p)
	local ref = React.useRef(nil)

	local callback = React.useCallback(function()
		local current = ref.current
		if current == nil then
			return
		end

		local dict = {}
		for i, lastVisibleResult in current.lastVisibleResults do
			dict[lastVisibleResult] = i - 1
		end

		local current2 = if p then p.current else nil
		local list = {}
		for _, v in current.seenOrder do
			table.insert(list, {
				emoji_id = emojiUnicodeToId(EmojiList[v].base),
				index = dict[v] or -1,
				click = if v == current2 then 1 else 0,
			})
		end

		ref.current = nil
		if p then
			p.current = nil
		end

		ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.ExpChatPresetActionConfig, {
			event_type = Constants.Analytics.EventTypes.Dismiss,
			component = Constants.Analytics.Components.EmojiDropdown,
			preset_items = HttpService:JSONEncode(list),
		}, Constants.Analytics.ExtendedStandardizedFields)
	end, { p })

	React.useEffect(function()
		if not flag then
			callback()
			return
		end

		local current = ref.current
		if current == nil then
			current = { seenOrder = {}, seenSet = {}, lastVisibleResults = {} }
			ref.current = current
			if p then
				p.current = nil
			end
		end

		for _, lastVisibleResult in lastVisibleResults do
			if not current.seenSet[lastVisibleResult] then
				current.seenSet[lastVisibleResult] = true
				table.insert(current.seenOrder, lastVisibleResult)
			end
		end

		current.lastVisibleResults = table.clone(lastVisibleResults)
	end, { flag, lastVisibleResults, p, callback })

	React.useEffect(function()
		return callback
	end, { callback })
end

return useEmojiDropdownDismissAnalytics