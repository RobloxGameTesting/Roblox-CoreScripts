local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)
local UnifiedLogging = require(parent.UnifiedLogging)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)

local v = {}

local class = {
	__index = function(self, key)
		if key == "analyticsData" then
			return self.getAnalyticsDataSnapshot()
		elseif key == "ancestorAnalyticsData" then
			return self.getAncestorAnalyticsDataSnapshot()
		end
		return nil
	end,
}

local function buildAnalyticsContextForClientBinding(p, items, data, data2)
	local currentComponentType = data2.currentComponentType
	local currentParserName = data2.currentParserName

	local currentLocalAnalyticsData

	local self = {
		getAnalyticsDataSnapshot = function()
			local clone = table.clone(p or v)
			if items then
				xpcall(function()
					for k, item in items do
						clone[k] = item(false).data
					end
				end, function(message)
					local v = {
						message = message,
						name = data2.debugName,
						componentType = currentComponentType,
						parserName = currentParserName,
					}
					if FFlagSduiErrorPaths then
						addSduiErrorContextFields(v, data2.errorContext)
					end
					SduiLogger.reportError(
						SduiErrors.SduiErrorType.FailedToComputeAnalyticsData,
						v,
						data2.appPage
					)
				end)
			end
			return if currentLocalAnalyticsData then Cryo.Dictionary.join(clone, currentLocalAnalyticsData) else clone
		end,

		getAncestorAnalyticsDataSnapshot = function()
			if data then
				local ancestorAnalyticsData = data.ancestorAnalyticsData or v
				local analyticsData = data.analyticsData or v
				return Cryo.Dictionary.join(ancestorAnalyticsData, analyticsData)
			end
			return v
		end,

		setLocalAnalyticsData = function(localAnalyticsData)
			currentLocalAnalyticsData = localAnalyticsData
		end,

		getCollectionData = function()
			if data and data.getCollectionData then
				return data.getCollectionData()
			end
			return nil
		end,
	}
	setmetatable(self, class)
	return self
end

return buildAnalyticsContextForClientBinding