local CorePackages = game:GetService("CorePackages")

local GameInvite = require(CorePackages.Workspace.Packages.GameInvite)
local GetCanSendAndCanCustomizeInvites = GameInvite.GetCanSendAndCanCustomizeInvites

local HttpRbxApiService = game:GetService("HttpRbxApiService")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local httpRequest = require(RobloxGui.Modules.Common.httpRequest)

return function(p: string, p2: number?)
	local result = httpRequest(HttpRbxApiService)

	local success, result2 = GetCanSendAndCanCustomizeInvites(result, p, p2):await()
	if success and result2 and result2.responseBody then
		return result2.responseBody.canPrompt, result2.responseBody.canCustomize
	end
	return false, false
end