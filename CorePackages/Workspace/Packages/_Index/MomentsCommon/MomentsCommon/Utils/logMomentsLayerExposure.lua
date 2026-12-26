local function logMomentsLayerExposure(kind: string, p)
	if kind == "" then
		return
	end

	local v = p
	if v == nil then
		if not game:GetEngineFeature("EnableLogFlagLinkedUserLayerExposure") then
			return
		end
		v = game:GetService("IXPService")
	end

	pcall(function()
		v:LogFlagLinkedUserLayerExposure(kind)
	end)
end

return logMomentsLayerExposure