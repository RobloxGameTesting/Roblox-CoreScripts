local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(isUserOptIn)
	return { isUserOptIn = isUserOptIn }
end)