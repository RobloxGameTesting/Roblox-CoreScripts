local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local HttpRbxApiService = game:GetService("HttpRbxApiService")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local GetGameNameAndDescription = require(CorePackages.Workspace.Packages.GameDetailRodux).GetGameNameAndDescription

local httpRequest = require(RobloxGui.Modules.Common.httpRequest)

local result = httpRequest(HttpRbxApiService)

local parent = script.Parent.Parent
local SetPlaceInfo = require(parent.Actions.SetPlaceInfo)

return function(p)
	return function(object)
		if p == 0 then
			return
		end
		GetGameNameAndDescription(result, p):andThen(function(p)
			object:dispatch(SetPlaceInfo(p.Name, p.Description))
		end):catch(function()
			warn("Unable to fetch place info for TrustAndSafety.")
		end)
	end
end