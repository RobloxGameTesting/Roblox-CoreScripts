local parent = script.Parent.Parent
local parent2 = parent.Parent
local Logging = require(parent2.AppCommonLib).Logging
local checkAndSendEvent = require(parent.Utils.checkAndSendEvent)

return function(p: string, state: string?, field: string?, origin: string?, associatedText: string?, errorCode: string?)
	local v = {}

	if state then
		v.state = state
	end
	if field then
		v.field = field
	end
	if origin then
		v.origin = origin
	end
	if associatedText then
		v.associatedText = associatedText
	end
	if errorCode ~= nil then
		if type(errorCode) ~= "string" then
			Logging.warn(
				"Failure logging authModalShown: Expected errorCode to be a string but got " .. type(errorCode)
			)
		end

		v.errorCode = tostring(errorCode)
	end

	checkAndSendEvent(p, "authModalShown", v)
end