local ExpChat = script:FindFirstAncestor("ExpChat")
local MessageEffect = require(ExpChat.MessageEffects.MessageEffect)
local getMessageEffects = require(ExpChat.MessageEffects.getMessageEffects)

local getBubbleChatDisplayText = require(script.Parent.getBubbleChatDisplayText)

local function isBorderlessBubbleChatMessage(message): boolean
	local messageEffects = getMessageEffects(getBubbleChatDisplayText(message))
	return table.find(messageEffects, MessageEffect.BorderlessBubbleChat) ~= nil
end

return isBorderlessBubbleChatMessage