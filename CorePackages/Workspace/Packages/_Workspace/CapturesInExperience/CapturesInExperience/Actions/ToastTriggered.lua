local Package = script.Parent.Parent
local parent = Package.Parent

local Rodux = require(parent.Rodux)

local CapturesToastType = require(Package.Enums.CapturesToastType)
local Types = require(Package.Types)

return Rodux.makeActionCreator(script.Name, function(toastType, toastConfig)
	return {
		toastType = toastType,
		toastConfig = toastConfig,
	}
end)