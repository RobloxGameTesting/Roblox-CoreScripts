local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local List = require(parent.llama).List

local isBorderlessBubbleChatMessage = require(script.Parent.isBorderlessBubbleChatMessage)
local getBubbleDurationInMillis = require(script.Parent.getBubbleDurationInMillis)
local getBubbleChatStartTimeMillis = require(script.Parent.getBubbleChatStartTimeMillis)

local function getDisplayedBubbleMessages(list, p: number, p2: number, p3: number)
	local foundIndex = 0
	for i = #list, 1, -1 do
		if list[i].isVisibleInBubbleChat and isBorderlessBubbleChatMessage(list[i]) then
			foundIndex = i
			break
		end
	end

	local v = if foundIndex == #list then foundIndex else foundIndex + 1

	return List.filter(list, function(item, p4)
		return p4 >= v
			and p4 > #list - p2
			and item.isVisibleInBubbleChat
			and p3 - getBubbleChatStartTimeMillis(item) < getBubbleDurationInMillis(item, p)
	end)
end

return getDisplayedBubbleMessages