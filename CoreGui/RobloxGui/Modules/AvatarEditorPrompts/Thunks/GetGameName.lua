local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local HttpRbxApiService = game:GetService("HttpRbxApiService")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Promise = require(CorePackages.Packages.Promise)

local httpRequest = require(RobloxGui.Modules.Common.httpRequest)

local result = httpRequest(HttpRbxApiService)

local parent = script.Parent
local parent2 = parent.Parent
local GameNameFetched = require(parent2.Actions.GameNameFetched)

local GetGameNameAndDescription = require(CorePackages.Workspace.Packages.GameDetailRodux).GetGameNameAndDescription

return function(object)
	if game.GameId == 0 then
		return Promise.resolve()
	end

	return GetGameNameAndDescription(result, game.GameId):andThen(function(p)
		object:dispatch(GameNameFetched(p.Name))

		return p.Name
	end, function()
		warn("Unable to get game name for Avatar Editor Prompts")
		return Promise.reject()
	end)
end