local CorePackages = game:GetService("CorePackages")
local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)

local parent = script.Parent.Parent

local SetPlayerIsBlocked = require(parent.Actions.SetPlayerIsBlocked)

local function BlockPlayer(player)
	return function(object)
		coroutine.wrap(function()
			if BlockingUtility:BlockPlayerAsync(player) then
				object:dispatch(SetPlayerIsBlocked(player, true))
			end
		end)()
	end
end

return BlockPlayer