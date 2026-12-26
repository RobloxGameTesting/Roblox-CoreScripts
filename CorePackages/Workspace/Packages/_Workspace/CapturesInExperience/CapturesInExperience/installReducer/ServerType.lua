local Package = script.Parent.Parent
local parent = Package.Parent

local ServerType = require(Package.Enums.ServerType)

local Rodux = require(parent.Rodux)

local ServerTypeDetected = require(Package.Actions.ServerTypeDetected)

local StandardServer = ServerType.StandardServer

return Rodux.createReducer(StandardServer, {
	[ServerTypeDetected.name] = function(_, p)
		return p.serverType
	end,
})