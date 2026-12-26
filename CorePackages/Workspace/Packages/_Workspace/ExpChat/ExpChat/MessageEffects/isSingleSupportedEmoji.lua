local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local EmojiList = require(parent.EmojiList)

local text = game:DefineFastString("ExpChatLargerSingularEmojiBlacklist", "")

local pattern = utf8.char(65039)

local function stripPresentationSelectors(text: string) -- 2 equivalent calls inferred from this helper
	return (string.gsub(text, pattern, ""))
end

local function getBlacklistedEmojiNames() -- 1 equivalent call inferred from this helper
	local blacklistedEmojiNames = {}
	for match in string.gmatch(text, "[^,%s]+") do
		blacklistedEmojiNames[match] = true
	end
	return blacklistedEmojiNames
end

local supportedEmojis

local function getSupportedEmojis()
	if not supportedEmojis then
		local blacklistedEmojiNames = getBlacklistedEmojiNames() -- inferred equivalent call
		local set = {}
		for k, emoji in EmojiList do
			if not blacklistedEmojiNames[k] then
				set[stripPresentationSelectors(emoji.base)] = true -- inferred equivalent call
			end
		end
		supportedEmojis = set
	end
	return supportedEmojis
end

local function isSingleSupportedEmoji(text: string): boolean
	local text2 = string.match(text, "^%s*(.-)%s*$")
	return getSupportedEmojis()[stripPresentationSelectors(text2)] == true -- inferred equivalent call
end

return isSingleSupportedEmoji