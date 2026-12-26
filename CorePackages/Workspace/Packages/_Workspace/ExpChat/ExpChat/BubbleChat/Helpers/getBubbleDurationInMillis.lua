local isBorderlessBubbleChatMessage = require(script.Parent.isBorderlessBubbleChatMessage)
local getBubbleChatDisplayText = require(script.Parent.getBubbleChatDisplayText)

local function getBubbleDurationInMillis(seconds, p: number): number
	if isBorderlessBubbleChatMessage(seconds) then
		return 3400
	end
	return p
end

return getBubbleDurationInMillis