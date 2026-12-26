local Package = script.Parent.Parent

local CapturesActivated = require(Package.Actions.CapturesActivated)
local CapturesDeactivated = require(Package.Actions.CapturesDeactivated)
local CapturesToastType = require(Package.Enums.CapturesToastType)
local ToastDismissed = require(Package.Actions.ToastDismissed)
local ToastTriggered = require(Package.Actions.ToastTriggered)

return function(flag: boolean, p: number?, callback, callback2, p2, p3)
	if (not p or p == 1) and not flag then
		callback(p2)
		callback2(CapturesActivated())
		callback2(ToastTriggered(CapturesToastType.CapturesActivated))
	elseif flag then
		callback(p3)
		callback2(CapturesDeactivated())
		callback2(ToastDismissed())
	end
end