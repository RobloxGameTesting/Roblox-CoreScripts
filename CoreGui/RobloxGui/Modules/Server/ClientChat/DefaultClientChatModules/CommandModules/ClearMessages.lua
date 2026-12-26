local Util = require(script.Parent:WaitForChild("Util"))

function ProcessMessage(text, object, _): boolean
	if string.sub(text, 1, 4):lower() == "/cls" or string.sub(text, 1, 6):lower() == "/clear" then
		local currentChannel = object:GetCurrentChannel()
		if currentChannel then
			currentChannel:ClearMessageLog()
		end
		return true
	end
	return false
end

return {
	[Util.KEY_COMMAND_PROCESSOR_TYPE] = Util.COMPLETED_MESSAGE_PROCESSOR,
	[Util.KEY_PROCESSOR_FUNCTION] = ProcessMessage,
}