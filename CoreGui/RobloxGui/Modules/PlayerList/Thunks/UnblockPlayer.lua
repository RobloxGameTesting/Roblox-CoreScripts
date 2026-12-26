local CorePackages = game:GetService("CorePackages")
local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)

local parent = script.Parent.Parent

local SetPlayerIsBlocked = require(parent.Actions.SetPlayerIsBlocked)

local function UnblockPlayer(player)
	return function(object)
		coroutine.wrap(function()
			if BlockingUtility:UnblockPlayerAsync(player) then
				object:dispatch(SetPlayerIsBlocked(player, false))
			end
		end)()
	end
end

return UnblockPlayer