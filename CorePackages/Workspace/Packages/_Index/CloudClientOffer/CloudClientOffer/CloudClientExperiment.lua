local function createCloudClientExperiment(object, kind: string)
	local function isTreatment()
		if kind == "" then
			return true
		end
		local success, result = pcall(function()
			return object:GetUserLayerVariables(kind)
		end)
		return success and type(result) == "table" and result.EnableCloudClientOffer == true
	end

	local function logExposure()
		if kind == "" then
			return
		end
		pcall(function()
			object:LogUserLayerExposure(kind)
		end)
	end

	return {
		isTreatment = isTreatment,
		logExposure = logExposure,
	}
end

return createCloudClientExperiment