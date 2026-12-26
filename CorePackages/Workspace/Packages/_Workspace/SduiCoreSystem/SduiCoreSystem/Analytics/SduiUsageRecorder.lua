local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local SduiUsageAnalytics = require(SduiCoreSystem.Analytics.SduiUsageAnalytics)

local defineFastInt = game:DefineFastInt("DiscoverySduiTypeUsageHundredthsPercent", 0)
local defineFastInt2 = game:DefineFastInt("DiscoverySduiParamUsageHundredthsPercent", 0)

local v = math.random(10000) <= defineFastInt
local v2 = math.random(10000) <= defineFastInt2

local valuesByKey = {}

local byPage = {}

local function getOrCreateAccumulator(a: string, b: string)
	local value = valuesByKey[a]
	if not value then
		value = {}
		valuesByKey[a] = value
	end
	local entry = value[b]
	if entry then
		return entry
	end
	local v = {
		types = {},
		props = {},
		actionTypes = {},
		actionParams = {},
		hasRecorded = false,
	}
	value[b] = v
	return v
end

local function getOrCreateGlobalSeen(page: string, version: string)
	local v = byPage[page]
	if not v then
		v = {}
		byPage[page] = v
	end
	local entry = v[version]
	if entry then
		return entry
	end
	local v3 = {
		types = {},
		props = {},
		actionTypes = {},
		actionParams = {},
	}
	v[version] = v3
	return v3
end

local function deltaAndCommit(items, dict)
	local result = {}
	for k, _ in items do
		if not dict[k] then
			result[k] = true
			dict[k] = true
		end
	end
	return result
end

local function recordComponentType(p: string, p2: string, key: string?)
	if not v or not key then
		return
	end
	local accumulator = getOrCreateAccumulator(p, p2)
	if not accumulator.types[key] then
		accumulator.types[key] = true
		accumulator.hasRecorded = true
	end
end

local function recordProp(p: string, p2: string, p3: string?, p4: string?)
	if not v2 or not p3 or not p4 then
		return
	end
	local accumulator = getOrCreateAccumulator(p, p2)
	local text = `{p3}.{p4}`
	if not accumulator.props[text] then
		accumulator.props[text] = true
		accumulator.hasRecorded = true
	end
end

local function recordActionType(p: string, p2: string, key: string?)
	if not v or not key then
		return
	end
	local accumulator = getOrCreateAccumulator(p, p2)
	if not accumulator.actionTypes[key] then
		accumulator.actionTypes[key] = true
		accumulator.hasRecorded = true
	end
end

local function recordActionParam(p: string, p2: string, p3: string?, p4: string?)
	if not v2 or not p3 or not p4 then
		return
	end
	local accumulator = getOrCreateAccumulator(p, p2)
	local text = `{p3}.{p4}`
	if not accumulator.actionParams[text] then
		accumulator.actionParams[text] = true
		accumulator.hasRecorded = true
	end
end

local function flushPageVersion(page: string, version: string)
	local value = valuesByKey[page]
	local v = value and value[version]
	if not v or not v.hasRecorded then
		return
	end

	local globalSeen = getOrCreateGlobalSeen(page, version)
	local componentTypes = deltaAndCommit(v.types, globalSeen.types)
	local props = deltaAndCommit(v.props, globalSeen.props)
	local actionTypes = deltaAndCommit(v.actionTypes, globalSeen.actionTypes)
	local actionParams = deltaAndCommit(v.actionParams, globalSeen.actionParams)

	value[version] = nil
	if next(value) == nil then
		valuesByKey[page] = nil
	end

	if next(componentTypes) ~= nil or next(actionTypes) ~= nil then
		SduiUsageAnalytics.sendTypeUsageEvent({
			page = page,
			version = version,
			componentTypes = componentTypes,
			actionTypes = actionTypes,
		})
	end

	if next(props) ~= nil or next(actionParams) ~= nil then
		SduiUsageAnalytics.sendParamUsageEvent({
			page = page,
			version = version,
			props = props,
			actionParams = actionParams,
		})
	end
end

local function flushAll()
	local list = {}
	for page, value in valuesByKey do
		for version, _ in value do
			table.insert(list, { page = page, version = version })
		end
	end
	for _, item in list do
		flushPageVersion(item.page, item.version)
	end
end

local duration = 1
local debounce = false

local function scheduleFlush()
	if debounce then
		return
	end
	debounce = true
	task.delay(duration, function()
		debounce = false
		flushAll()
	end)
end

local function isTypeSamplingEnabled()
	return v
end

local function isParamSamplingEnabled()
	return v2
end

local function _resetAllForTesting()
	valuesByKey = {}
	byPage = {}
	debounce = false
end

local function _setSamplingForTesting(a: boolean, b: boolean)
	v = a
	v2 = b
end

local function _setFlushDelayForTesting(p: number)
	duration = p
end

return {
	recordComponentType = recordComponentType,
	recordProp = recordProp,
	recordActionType = recordActionType,
	recordActionParam = recordActionParam,
	scheduleFlush = scheduleFlush,
	isTypeSamplingEnabled = isTypeSamplingEnabled,
	isParamSamplingEnabled = isParamSamplingEnabled,
	_flushAllForTesting = flushAll,
	_resetAllForTesting = _resetAllForTesting,
	_setSamplingForTesting = _setSamplingForTesting,
	_setFlushDelayForTesting = _setFlushDelayForTesting,
}