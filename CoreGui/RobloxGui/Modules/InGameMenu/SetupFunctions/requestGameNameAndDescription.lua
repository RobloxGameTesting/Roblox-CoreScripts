local HttpRbxApiService = game:GetService("HttpRbxApiService")
local CorePackages = game:GetService("CorePackages")

local Package = script.Parent.Parent

local SetGameNameAndDescription = require(Package.Actions.SetGameNameAndDescription)

local result = require(Package.Network.httpRequest)(HttpRbxApiService)

local GetGameNameAndDescription = require(CorePackages.Workspace.Packages.GameDetailRodux).GetGameNameAndDescription

local function requestGameNameAndDescription(object)
	if game.GameId == 0 then
		return
	end

	GetGameNameAndDescription(result, game.GameId):andThen(function(p)
		object:dispatch(SetGameNameAndDescription(p.Name, p.Description))
	end):catch(function()
		warn("Unable to retrieve game name for in game menu")
	end)
end

return requestGameNameAndDescription