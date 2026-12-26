local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent

local SduiErrors = require(SduiCoreSystem.SduiErrors)
local SduiLogger = require(SduiCoreSystem.SduiLogger)

local FFlagSduiHostedDependencies = require(parent.SharedFlags).FFlagSduiHostedDependencies

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)

local function createSduiServiceDependenciesStore()
	local currentDependencies

	local v = if FFlagSduiHostedDependencies then {} else nil

	local v2 = if FFlagSduiHostedDependencies
		then {
			__index = function(self, key)
				return if currentDependencies then currentDependencies[key] else nil
			end,
		}
		else nil

	local function setDependencies(dependencies)
		currentDependencies = dependencies
	end

	local function setScopedDependencies(key: string, scopedDependencies)
		local list = v[key]
		if list == nil then
			list = {}
			v[key] = list
		end
		local object = setmetatable(table.clone(scopedDependencies), v2)
		table.insert(list, object)
		return function()
			local index = table.find(list, object)
			if index then
				table.remove(list, index)
			end
			if #list == 0 and v[key] == list then
				v[key] = nil
			end
		end
	end

	local function getDependencies(key: string)
		local dependencies = currentDependencies
		if FFlagSduiHostedDependencies then
			local entry = v[key]
			dependencies = if entry then entry[#entry] else currentDependencies
		end
		if dependencies == nil then
			SduiLogger.reportError(
				SduiErrors.SduiErrorType.GetNilDependencies,
				{ message = "Getting dependencies before they were set" },
				key
			)
		end
		return dependencies
	end

	return {
		getDependencies = getDependencies,
		setDependencies = setDependencies,
		setScopedDependencies = if FFlagSduiHostedDependencies then setScopedDependencies else nil,
	}
end

local sduiServiceDependenciesStore

local function getSduiServiceDependenciesStore()
	if sduiServiceDependenciesStore == nil then
		sduiServiceDependenciesStore = createSduiServiceDependenciesStore()
	end
	return sduiServiceDependenciesStore
end

return getSduiServiceDependenciesStore