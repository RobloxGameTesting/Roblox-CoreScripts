local RoactAppExperiment = script:FindFirstAncestor("RoactAppExperiment")

local React = require(RoactAppExperiment.Parent.React)
local usePrevious = require(script.Parent.usePrevious)
local useIXPService = require(RoactAppExperiment.useIXPService)

local function getLayerNamesKey(list) -- 1 equivalent call inferred from this helper
	local layerNamesKey = ""
	for i, item in ipairs(list) do
		if i > 1 then
			layerNamesKey ..= ","
		end
		layerNamesKey ..= item
	end
	return layerNamesKey
end

local function makeUseExperiment(key, key2, key3, key4, key5)
	local function useExperiment(list, callback, flag: boolean?)
		if flag == nil then
			flag = true
		end

		local ixpService = useIXPService()

		assert(type(list) == "table", "useExperiment expects layerNames to be a list of layers")
		assert(type(callback) == "function", "useExperiment expects mapLayers to be a function")

		local function getNewLayerToVariables()
			local newLayerToVariables = {}
			for _, item in ipairs(list) do
				newLayerToVariables[item] = ixpService[key3](ixpService, item)
				if newLayerToVariables[item] and not next(newLayerToVariables[item]) then
					newLayerToVariables[item] = nil
				end
			end

			return newLayerToVariables
		end

		local function getLoadingStatus() -- 1 equivalent call inferred from this helper
			return ixpService[key2](ixpService)
		end

		local state, setState = React.useState(getNewLayerToVariables)
		local state2, setState2 = React.useState(getLoadingStatus)
		local layerNamesKey = getLayerNamesKey(list) -- inferred equivalent call
		React.useEffect(function()
			if ixpService == nil then
				return function() end
			end

			local function updateStateLayerData() -- 2 equivalent calls inferred from this helper
				local loadingStatus = getLoadingStatus() -- inferred equivalent call
				local newLayerToVariables = getNewLayerToVariables()

				setState(function(items)
					local flag = not next(items)
					if (not next(newLayerToVariables)) ~= flag then
						return newLayerToVariables
					end
					return items
				end)

				setState2(loadingStatus)
			end

			local connection = ixpService[key]:Connect(function(_)
				updateStateLayerData() -- inferred equivalent call
			end)

			updateStateLayerData() -- inferred equivalent call

			return function()
				if connection ~= nil then
					connection:Disconnect()
				end
			end
		end, { ixpService, layerNamesKey })

		local previous = usePrevious(state2) or Enum.IXPLoadingStatus.None

		React.useEffect(function()
			if
				flag
				and ixpService ~= nil
				and state2 == Enum.IXPLoadingStatus.Initialized
				and previous ~= Enum.IXPLoadingStatus.Initialized
			then
				for _, item in ipairs(list) do
					local ixpLoadingStatus = ixpService[key5](ixpService, item)
					if ixpLoadingStatus == Enum.IXPLoadingStatus.Initialized then
						ixpService[key4](ixpService, item)
					end
				end
			end
		end, {
			ixpService,
			layerNamesKey,
			flag,
			state2,
			previous,
		})

		return callback(state)
	end

	return useExperiment
end

return makeUseExperiment