local CorePackages = game:GetService("CorePackages")
local HttpRbxApiService = game:GetService("HttpRbxApiService")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local httpRequest = require(RobloxGui.Modules.Common.httpRequest)

local Url = require(CorePackages.Workspace.Packages.Http).Url

local fn = httpRequest(HttpRbxApiService)

return function(p)
	local text = string.format("%s/v3/outfits/%s/details", Url.AVATAR_URL, tostring(p))

	return fn(text, "GET"):andThen(function(p)
		local responseBody = p.responseBody

		return responseBody.name
	end)
end