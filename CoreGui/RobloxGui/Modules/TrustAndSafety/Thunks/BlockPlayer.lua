local CorePackages = game:GetService("CorePackages")
local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)

local parent = script.Parent.Parent
local ShowToast = require(parent.Actions.ShowToast)

local function BlockPlayer(player, p, p2)
	return function(object)
		coroutine.wrap(function()
			if BlockingUtility:BlockPlayerAsync(player) then
				object:dispatch(ShowToast(p, p2))
			end
		end)()
	end
end

return BlockPlayer