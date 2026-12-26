local parent = script.Parent.Parent
local checkAndSendEvent = require(parent.Utils.checkAndSendEvent)

return function(p: string, field: string?, state: string?, origin: string?, entered, associatedText: string?)
	local v = {}

	if field then
		v.field = field
	end

	if state then
		v.state = state
	end

	if origin then
		v.origin = origin
	end

	if entered ~= nil then
		v.entered = tostring(entered)
	end

	if associatedText then
		v.associatedText = associatedText
	end

	checkAndSendEvent(p, "authFormInteraction", v)
end