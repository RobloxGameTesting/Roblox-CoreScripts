local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Analytics = require(Package.Services.Analytics)

local list = { Analytics }

local function SendCounter(p)
	return Thunk.new(script.Name, list, function(_, analytics)
		local analytics2 = analytics[Analytics]

		analytics2.sendCounter(p)
	end)
end

return SendCounter