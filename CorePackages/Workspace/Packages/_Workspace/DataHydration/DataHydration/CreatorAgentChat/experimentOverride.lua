local isEnabled = game:DefineFastFlag("DebugMyStatsExperienceAgentSpec", false)

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)
local acpSession = require(script.Parent.Types.acpSession)
local SharedFlags = require(parent.SharedFlags)
local FFlagDataHydrationAccountReset = SharedFlags.FFlagDataHydrationAccountReset
local FFlagBuildExperienceAdvancedPreviewSpecs = SharedFlags.FFlagBuildExperienceAdvancedPreviewSpecs
local signal = Signals.createSignal
if FFlagDataHydrationAccountReset and isEnabled then
	signal = require(parent.SignalsUtils).createSessionScopedSignal
end

local fn, fn2 = signal({})
local fn3, fn4 = signal({})
local v = {}
local function fn5(_)
	return v
end
local function fn6(_) end
if FFlagDataHydrationAccountReset and isEnabled then
	fn5, fn6 = signal({})
end

local function normalize(kind: string?): string? -- 1 equivalent call inferred from this helper
	return (kind == nil or kind == "" or kind == "latest") and "" or kind
end

local function getState(key: string?, p)
	local v = if key ~= nil then fn(p or false)[key] else nil
	return {
		isSet = v ~= nil,
		specVersion = if v == nil or v.specVersion == "" then nil else v.specVersion,
		specName = if FFlagBuildExperienceAdvancedPreviewSpecs and v ~= nil then v.specName else nil,
	}
end

local function isPending(key: string?): boolean -- 5 equivalent calls inferred from this helper
	return key ~= nil and fn3(false)[key] == true
end

local function writeDisplay(key: string, p: string?, value, specName)
	local clone = table.clone(fn(false))
	local clone2 = table.clone(value or clone[key] or {
		clientToolConfig = { mode = "exclude", tools = {} },
	})
	clone2.specVersion = normalize(p) -- inferred equivalent call
	if FFlagBuildExperienceAdvancedPreviewSpecs and value == nil then
		clone2.specName = specName
	end
	clone[key] = clone2
	fn2(clone)
end

local function setPendingFlag(key: string, pending: boolean) -- 6 equivalent calls inferred from this helper
	if isPending(key) == pending then -- inferred equivalent call
		return
	end
	local clone = table.clone(fn3(false))
	if pending then
		clone[key] = true
	else
		clone[key] = nil
	end
	fn4(clone)
end

local function getKey(kind: string?): string?
	if kind ~= nil and kind ~= "" then
		return `session:{kind}`
	end
	return nil
end

local count = 0

local function createPendingKey(): string
	count += 1
	return `pending:{count}`
end

local function set(value: string?, value2: string?, specName)
	if value == nil then
		return
	end
	writeDisplay(value, value2, nil, specName)
	setPendingFlag(value, true) -- inferred equivalent call
end

local function hydrate(key: string?, p: string?, p2)
	if key == nil or isPending(key) or fn5(false)[key] ~= nil then -- inferred equivalent call
		return
	end
	writeDisplay(key, p, p2)
end

local function clear(key: string?)
	if key == nil then
		return
	end
	local clone = table.clone(fn(false))
	clone[key] = nil
	fn2(clone)
	setPendingFlag(key, false) -- inferred equivalent call
	local clone2 = table.clone(fn5(false))
	clone2[key] = nil
	fn6(clone2)
end

local function consumePending(p: string?)
	if p == nil or not isPending(p) then -- inferred equivalent call
		return
	end
	setPendingFlag(p, false) -- inferred equivalent call
end

local function buildPromptPayload(key: string)
	local clone = table.clone(fn(false)[key])
	if fn5(false)[key] == false then
		clone.specVersion = ""
		if FFlagBuildExperienceAdvancedPreviewSpecs then
			clone.specName = nil
		end
	end

	if
		FFlagBuildExperienceAdvancedPreviewSpecs
		and clone.specName == "build-on-mobile-advanced"
		and clone.specVersion == ""
	then
		clone.specVersion = "latest"
	end

	return clone
end

local function selectInternal(key: string, flag: boolean)
	if not getState(key).isSet then
		writeDisplay(key, nil)
	end
	local clone = table.clone(fn5(false))
	clone[key] = flag
	fn6(clone)
	setPendingFlag(key, true) -- inferred equivalent call
end

return {
	isEnabled = function()
		return isEnabled
	end,
	getKey = getKey,
	selectInternal = selectInternal,
	getInternalSelection = function(key: string, p)
		local isSelected = fn5(p)[key]
		local state = getState(key, p)
		return {
			isSelected = if isSelected ~= nil
				then isSelected
				else state.specVersion ~= nil or state.specName == "build-on-mobile-advanced",
			previewHash = state.specVersion,
			previewSpecName = state.specName,
		}
	end,
	hasInternalEdit = function(key: string?): boolean
		return key ~= nil and fn5(false)[key] ~= nil
	end,
	normalize = normalize,
	createPendingKey = createPendingKey,
	getState = getState,
	getStateSignal = function(p: string?)
		return Signals.createComputed(function(p2)
			return getState(p, p2)
		end)
	end,
	get = function(p: string?)
		return getState(p, nil).specVersion
	end,
	has = function(p: string?)
		return getState(p, nil).isSet
	end,
	isPending = isPending,
	set = set,
	hydrate = hydrate,
	clear = clear,
	consumePending = consumePending,
	move = function(key: string?, key2: string?)
		local result = fn(false)
		if key == nil or key2 == nil or result[key] == nil or key == key2 then
			return
		end
		local clone = table.clone(result)
		clone[key2] = clone[key]
		clone[key] = nil
		fn2(clone)
		local clone2 = table.clone(fn5(false))
		clone2[key2] = clone2[key]
		clone2[key] = nil
		fn6(clone2)
		local pending = isPending(key) -- inferred equivalent call
		setPendingFlag(key, false) -- inferred equivalent call
		setPendingFlag(key2, pending) -- inferred equivalent call
	end,

	getExperiment = function(key: string?)
		local state = getState(key, nil)

		local v = FFlagBuildExperienceAdvancedPreviewSpecs
			and state.specName == "build-on-mobile-advanced"
			and fn5(false)[key] ~= false
		if not isEnabled or state.specVersion == nil and not v then
			return nil
		end
		return buildPromptPayload(key)
	end,

	getPromptExperiment = function(p: string?)
		local state = getState(p, nil)
		if not isEnabled or not isPending(p) or not state.isSet then -- inferred equivalent call
			return nil
		end
		return buildPromptPayload(p)
	end,
}