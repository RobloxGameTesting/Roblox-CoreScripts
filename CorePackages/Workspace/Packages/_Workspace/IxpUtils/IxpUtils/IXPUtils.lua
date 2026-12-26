local IXPService = game:GetService("IXPService")

local parent = script.Parent
local parent2 = parent.Parent

local ArgCheck = require(parent2.ArgCheck)
local Symbol = require(parent2.AppCommonLib).Symbol
local Dash = require(parent2.Dash)
local React = require(parent2.React)
local RoactAppExperiment = require(parent2.RoactAppExperiment)
local useUserExperiment = RoactAppExperiment.useUserExperiment
local ExperimentCacheManager = require(parent2.ExperimentCacheManager).ExperimentCacheManager
local FFlagAXLegacyIXPExposureLogging = require(parent2.SharedFlags).FFlagAXLegacyIXPExposureLogging

local logger = require(parent2.AppDebug).LogTree.logger("ax.ixp")

local lastValue = Symbol.named("NO_VALUE")

local v = IXPService
local connectUserLayer = RoactAppExperiment.connectUserLayer
local v2 = ExperimentCacheManager.default

local IXPUtils = {}

function IXPUtils.defineIXPTest(node)
	local ixpTest = {
		name = node.name,

		layer = node.layer,

		recordExposure = if node.recordExposure then node.recordExposure else false,

		logExposureEnabled = if FFlagAXLegacyIXPExposureLogging then node.logExposureEnabled else nil,

		getIsUserInExperiment = node.getIsUserInExperiment,

		isEnabled = function()
			return node.getDependentFlagsEnabled() and (node.getEnabledFlag() or node.getEnabledForAllFlag())
		end,

		isEnabledForAll = function()
			return node.getDependentFlagsEnabled() and node.getEnabledForAllFlag()
		end,
	}

	logger:info(
		"[Define IXP Test] {}, layer: {}, isEnabled: {}, isEnabledForAll: {}",
		ixpTest.name,
		ixpTest.layer,
		ixpTest.isEnabled(),
		ixpTest.isEnabledForAll()
	)

	local variables = node.variables
	for name, mapLayerToValue in variables do
		ixpTest[name] = {
			name = name,
			ixpTest = ixpTest,
			mapLayerToValue = mapLayerToValue,
			lastValue = lastValue,
		}
	end

	return ixpTest
end

local function readLayerVariablesForTest(state)
	state.usedExperimentCacheManager = state.usedExperimentCacheManager
		or v:GetUserStatusForLayer(state.layer) ~= Enum.IXPLoadingStatus.Initialized

	local layerVariables
	if state.usedExperimentCacheManager then
		layerVariables = v2:getLayerVariables(state.layer)
	else
		layerVariables = v:GetUserLayerVariables(state.layer)
	end

	return layerVariables or {}
end

local function mapTestVariable(state, p)
	local ixpTest = state.ixpTest
	if not p then
		p = readLayerVariablesForTest(ixpTest)
	end
	local lastValue = state.mapLayerToValue(p, ixpTest.isEnabledForAll())
	if lastValue ~= state.lastValue then
		logger:info("[Read IXP Variable] {} {} = {}", ixpTest.name, state.name, lastValue)
		state.lastValue = lastValue
	end
	return lastValue
end

local function accessLayer(ixpTest, byLayer) -- 2 equivalent calls inferred from this helper
	if ixpTest.usedExperimentCacheManager then
		return nil
	end
	return byLayer[ixpTest.layer]
end

local function doConnectTestVariables(items, list, flag: boolean)
	return connectUserLayer(list, function(p)
		local mappedTestVariables = {}
		for k, item in items do
			local ixpTest = item.ixpTest
			if ixpTest.isEnabled() then
				local accessLayer2 = accessLayer(ixpTest, p) -- inferred equivalent call
				mappedTestVariables[k] = mapTestVariable(item, accessLayer2)
			end
		end
		return mappedTestVariables
	end, flag)
end

function IXPUtils.connectTestVariables(items)
	local layerSet = {}
	local layerSet2 = {}
	local items2 = {}
	local items3 = {}

	for k, item in items do
		local ixpTest = item.ixpTest
		if ixpTest.recordExposure then
			layerSet2[ixpTest.layer] = true
			items3[k] = item
		else
			layerSet[ixpTest.layer] = true
			items2[k] = item
		end
	end

	local list = {}

	local list2 = Dash.keys(layerSet)
	if #list2 > 0 then
		table.sort(list2)
		table.insert(list, doConnectTestVariables(items2, list2, false))
	end

	local list3 = Dash.keys(layerSet2)
	if #list3 > 0 then
		table.sort(list3)
		table.insert(list, doConnectTestVariables(items3, list3, true))
	end

	return Dash.pipe(table.unpack(list))
end

function IXPUtils.useTestVariables(...)
	local args = { ... }
	local ixpTest
	for _, arg in args do
		if ixpTest then
			ArgCheck.assert(
				arg.ixpTest == ixpTest,
				"All test variables passed to IXPUtils.useTestVariables must belong to same IXP test."
			)
		else
			ixpTest = arg.ixpTest
		end
	end

	return useUserExperiment({ ixpTest.layer }, function(p)
		local accessLayer2 = accessLayer(ixpTest, p) -- inferred equivalent call

		local mappedTestVariables = {}
		for k, arg in args do
			if ixpTest.isEnabled() then
				mappedTestVariables[k] = mapTestVariable(arg, accessLayer2)
			end
		end

		return table.unpack(mappedTestVariables)
	end, ixpTest.recordExposure)
end

local function readTestVariableImpl(state, byLayer) -- 2 equivalent calls inferred from this helper
	local ixpTest = state.ixpTest

	if not ixpTest.isEnabled() then
		return nil
	end
	local v = if byLayer then byLayer[ixpTest.layer] else nil
	return mapTestVariable(state, v)
end

function IXPUtils.readTestVariable(state)
	return readTestVariableImpl(state) -- inferred equivalent call
end

function IXPUtils.getFromLayers(p, state)
	return readTestVariableImpl(state, p) -- inferred equivalent call
end

function IXPUtils.logExposure(p)
	logger:debug("LogUserLayerExposure: {}", p.layer)
	v:LogUserLayerExposure(p.layer)
end

function IXPUtils.logLayerExposure(p: string)
	logger:debug("LogLayerExposure: {}", p)
	v:LogUserLayerExposure(p)
end

function IXPUtils.logExperimentExposure(data): boolean
	logger:debug("LogExperimentExposure: {}", data.layer)
	if
		data.isEnabled()
		and data.getIsUserInExperiment
		and data.getIsUserInExperiment(readLayerVariablesForTest(data))
	then
		v:LogUserLayerExposure(data.layer)
		return true
	end

	return false
end

function IXPUtils.useLogExposureOnce(p)
	local ref = React.useRef(false)

	return React.useCallback(function()
		if not ref.current then
			IXPUtils.logExposure(p)
			ref.current = true
		end
	end, { p.layer })
end

function IXPUtils.setMocksForTesting(p, p2, value)
	v = p or v
	connectUserLayer = p2 or connectUserLayer
	v2 = value or v2
end

function IXPUtils.restoreDefaultsAfterTesting()
	v = IXPService
	connectUserLayer = RoactAppExperiment.connectUserLayer
	v2 = ExperimentCacheManager.default
end

return IXPUtils