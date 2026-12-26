local Players = game:GetService("Players")
local ExpChat = script:FindFirstAncestor("ExpChat")

local isGlobalMessagePrefixEnabled = require(ExpChat.isGlobalMessagePrefixEnabled)
local isGlobalChatMessage = require(ExpChat.isGlobalChatMessage)

local function formatGlobalChatPrefix(text: string, p, kind: string?, p2): string
	local v = p2 or Players

	if not isGlobalMessagePrefixEnabled() then
		return text
	end

	if not isGlobalChatMessage(p) or #text == 0 then
		return text
	end

	if kind == nil or kind == "" then
		return text
	end

	local userId = tonumber(p.userId)
	if userId == nil or v:GetPlayerByUserId(userId) == nil then
		return text
	end

	local localPlayer = v.LocalPlayer
	if localPlayer ~= nil and userId == localPlayer.UserId then
		return text
	end

	local match, match2 = string.match(text, "^(<font[^>]*>)(.*)$")
	if match ~= nil and match2 ~= nil then
		return `{match}{kind} · {match2}`
	end

	return `{kind} · {text}`
end

return formatGlobalChatPrefix