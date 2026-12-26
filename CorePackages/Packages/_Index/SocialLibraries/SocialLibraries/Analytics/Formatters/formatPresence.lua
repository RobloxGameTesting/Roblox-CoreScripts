local Package = script.Parent.Parent.Parent
local dependencies = require(Package.dependencies)
local Enums = require(Package.Analytics.Enums)
local PresenceTypes = Enums.PresenceTypes
local presenceType = dependencies.RoduxPresence.Enums.PresenceType

local rawValues = {
	[presenceType.InGame] = PresenceTypes.InGame.rawValue(),
	[presenceType.InStudio] = PresenceTypes.InStudio.rawValue(),
	[presenceType.Offline] = PresenceTypes.Offline.rawValue(),
	[presenceType.Online] = PresenceTypes.Online.rawValue(),
}

return function(key)
	return rawValues[key]
end