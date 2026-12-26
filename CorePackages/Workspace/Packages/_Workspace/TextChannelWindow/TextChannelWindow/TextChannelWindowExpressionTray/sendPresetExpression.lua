local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local Logger = require(TextChannelWindow.Logger)
local sendPreset = require(script.Parent.sendPreset)

local function sendPresetExpression(p: string, p2): boolean
	local result = sendPreset(p, p2)
	if result ~= "Sent" then
		if result == "NoChannel" then
			Logger:warning("Preset not sent: no reachable channel")
		elseif result == "DirectChat" then
			Logger:warning("Preset not sent: direct chats do not support Quick Words")
		end
		return false
	end
	return true
end

return sendPresetExpression