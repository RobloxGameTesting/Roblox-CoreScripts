local parent = script.Parent.Parent
local parent2 = parent.Parent

local Rodux = require(parent2.Rodux)

local Types = require(parent.Types)

return Rodux.makeActionCreator(script.Name, function(capture, sessionId: string)
	return {
		capture = capture,
		sessionId = sessionId,
	}
end)