local IXPService = game:GetService("IXPService")

local function getIxpLayerData(p: string)
	local success, result = pcall(function()
		return IXPService:GetUserLayerVariables(p)
	end)

	return success and result or nil
end

local function logUserLayerExposure(p: string)
	pcall(function()
		IXPService:LogUserLayerExposure(p)
	end)
end

return {
	getIxpLayerData = getIxpLayerData,
	logUserLayerExposure = logUserLayerExposure,
}