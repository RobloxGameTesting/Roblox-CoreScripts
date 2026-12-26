local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)

local CollectionViews = require(parent.CollectionViews)
local CollectionViewTypes = CollectionViews.CollectionViewTypes
local CollectionItemSize = CollectionViewTypes.CollectionItemSize
local Signals = require(parent.Signals)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiComponentDefinitions = require(ServerDrivenUi.System.SduiComponentDefinitions)
local SduiInstrumentation = SduiCoreSystem.SduiInstrumentation
local SduiLogger = SduiCoreSystem.SduiLogger
local SduiTemplateRegistry = SduiCoreSystem.SduiTemplateRegistry
local SduiUsageRecorder = SduiCoreSystem.SduiUsageRecorder
local recordV1RegisteredTemplates = SduiCoreSystem.recordV1RegisteredTemplates
local useSduiDataStore = require(ServerDrivenUi.DataStore.useSduiDataStore)
local SduiErrors = SduiCoreSystem.SduiErrors

local FFlagLuaAppLayoutParamsInContext = require(parent.SharedFlags).FFlagLuaAppLayoutParamsInContext

local options = {
	numColumns = 3,
	fractionalItemAmount = 0,
	columnGap = 24,
	sideMargin = 24,
	verticalPadding = 16,
}

local useSduiDependencies = require(ServerDrivenUi.System.useSduiDependencies)

local function useSduiContext(data)
	local sduiInstrumentation = React.useMemo(function()
		return SduiInstrumentation.new()
	end, {})
	sduiInstrumentation:startTimerFlow("useSduiContext")

	local dependencies = useSduiDependencies(sduiInstrumentation)

	local componentDefinitions = React.useMemo(function()
		return data.componentDefinitions or SduiComponentDefinitions.new()
	end, { data.componentDefinitions })

	local sduiTemplateRegistry = React.useMemo(function()
		return SduiTemplateRegistry.new(data.templates)
	end, { data.templates })
	React.useEffect(function()
		recordV1RegisteredTemplates(data.appPage, data.templates)
		SduiUsageRecorder.scheduleFlush()
	end, { data.appPage, data.templates })

	local dataStore = useSduiDataStore()

	local callback
	if FFlagLuaAppLayoutParamsInContext then
		local signal = React.useMemo(function()
			return Signals.createSignal(options)
		end, {})

		callback = React.useCallback(function(key)
			return Signals.createComputed(function(p)
				if data.pageLayoutConfig then
					local fn = data.pageLayoutConfig[key] or data.pageLayoutConfig[CollectionItemSize.Small]
					return fn(p)
				end
				SduiLogger.reportError(
					SduiErrors.SduiErrorType.NoPageLayoutConfig,
					{
						message = `No page layout config available for {data.appPage}, returning default config`,
					},
					data.appPage
				)

				return (signal(p))
			end)
		end, { data.pageLayoutConfig })
	end

	local result = React.useMemo(
		function()
			local self = {
				dependencies = dependencies,
				appPage = data.appPage,
				dataUpdatedTimestamp = data.dataUpdatedTimestamp,
				componentDefinitions = componentDefinitions,
				templateRegistry = sduiTemplateRegistry,
				dataStore = dataStore,
				getPageLayoutConfig = if FFlagLuaAppLayoutParamsInContext then callback else nil,
			}

			setmetatable(self, {
				__tostring = function(): string
					return "SduiContext"
				end,
			})
			return self
		end,
		{
			dependencies,
			data.appPage,
			data.dataUpdatedTimestamp,
			componentDefinitions,
			sduiTemplateRegistry,
			dataStore,
			if FFlagLuaAppLayoutParamsInContext then callback else nil,
		}
	)
	sduiInstrumentation:stopTimerFlow("useSduiContext", result)
	return result
end

return useSduiContext