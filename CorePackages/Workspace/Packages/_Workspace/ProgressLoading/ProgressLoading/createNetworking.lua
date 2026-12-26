local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local HttpService = game:GetService("HttpService")

local requestInternalWrapper = require(parent.Http).NetworkLayers.requestInternalWrapper

return requestInternalWrapper(HttpService)