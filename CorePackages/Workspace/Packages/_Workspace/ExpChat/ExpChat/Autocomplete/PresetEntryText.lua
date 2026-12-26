local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)

local getPresetIconRichText = ExpChatShared.getPresetIconRichText

local function getIconSuffix(p: number): string -- 2 equivalent calls inferred from this helper
	return ` {getPresetIconRichText(p)}`
end

local function decorate(p: string, p2: number)
	return p .. getIconSuffix(p2) -- inferred equivalent call
end

local function undecorate(text: string, p: number): string
	local iconSuffix = getIconSuffix(p) -- inferred equivalent call
	if string.sub(text, -#iconSuffix) == iconSuffix then
		return string.sub(text, 1, #text - #iconSuffix)
	end
	return text
end

return {
	decorate = decorate,
	undecorate = undecorate,
}