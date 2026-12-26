local IXPService = game:GetService("IXPService")

local function makeExperiment(key: string, key2: string, key3: string, key4: string, key5: string)
	local list = {
		key,
		key2,
		key3,
		key4,
		key5,
	}

	for _, item in list do
		if not IXPService[item] then
			error(
				"makeExperiment factory expects configured members to exist on IXPService. Member " .. item
					.. " not found"
			)
		end
	end

	return function(instance, list, callback, flag: boolean?)
		if flag == nil then
			flag = true
		end

		assert(type(list) == "table", "makeExperiment expects layerNames to be a list of layers")
		assert(type(callback) == "function", "makeExperiment expects mapLayers to be a function")

		local function updateStateLayerData(layerLoadingStatus: string)
			local layerToVariables = {}
			for _, item in ipairs(list) do
				layerToVariables[item] = IXPService[key3](IXPService, item)
			end

			callback({
				layerToVariables = layerToVariables,
				layerLoadingStatus = layerLoadingStatus,
			})
		end

		local function logAllLayersExposure()
			for _, item in ipairs(list) do
				local ixpLoadingStatus = IXPService[key5](IXPService, item)
				if ixpLoadingStatus == Enum.IXPLoadingStatus.Initialized then
					IXPService[key4](IXPService, item)
				end
			end
		end

		local layerLoadingStatus = IXPService[key2](IXPService)
		updateStateLayerData(layerLoadingStatus)

		local connection = IXPService[key]:Connect(function()
			local ixpLoadingStatus = IXPService[key2](IXPService)
			updateStateLayerData(ixpLoadingStatus)

			if flag and ixpLoadingStatus == Enum.IXPLoadingStatus.Initialized then
				logAllLayersExposure()
			end
		end)

		instance.Destroying:Once(function()
			connection:Disconnect()
		end)

		return connection
	end
end

return makeExperiment