local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local throttleUserId = require(script.Parent.throttleUserId)

return function(callback)
	return function()
		local localPlayer = dependencies.Players.LocalPlayer
		if not localPlayer or not localPlayer.UserId then
			return false
		end
		return throttleUserId({ throttle = callback(), userId = localPlayer.UserId })
	end
end