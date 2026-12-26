local Package = script.Parent.Parent

local Analytics = require(Package.Services.Analytics)
local Thunk = require(Package.Thunk)

local list = { Analytics }

local function sendEvent(a, b)
	return Thunk.new(script.Name, list, function(_, analytics)
		local analytics2 = analytics[Analytics]

		analytics2.signalEvent(a, b)
	end)
end

return sendEvent