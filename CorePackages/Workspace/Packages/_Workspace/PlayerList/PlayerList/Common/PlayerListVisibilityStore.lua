local parent = script.Parent.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local signal, fn = Signals.createSignal(true)

local currentShouldPersistVisibility = false

local function setShouldPersistVisibility(shouldPersistVisibility: boolean)
	currentShouldPersistVisibility = shouldPersistVisibility
end

local function setVisible(playerListVisible: boolean)
	fn(playerListVisible)
	if currentShouldPersistVisibility then
		UserSettings().GameSettings.PlayerListVisible = playerListVisible
	end
end

local signal2, fn2 = Signals.createSignal({})

local computed = Signals.createComputed(function(p)
	return signal(p) and next(signal2(p)) == nil
end)

local v

local function setTempHide(key: string, tempHide: boolean?)
	local flag = next(signal2(false)) == nil
	fn2(function(p)
		local clone = table.clone(p)
		clone[key] = if tempHide then true else nil
		return clone
	end)
	local flag2 = next(signal2(false)) == nil
	if flag and not flag2 then
		v = signal(false)
	elseif not flag and flag2 and v ~= nil then
		local v2 = v
		v = nil
		if signal(false) ~= v2 then
			fn(v2)
		end
	end
end

local function setTempHideSnapshot(tempHideSnapshot: boolean)
	if v ~= nil then
		v = tempHideSnapshot
	end
end

local function reset()
	currentShouldPersistVisibility = false
	v = nil
	fn2({})
	fn(true)
end

return {
	getVisible = signal,
	setVisible = setVisible,
	setShouldPersistVisibility = setShouldPersistVisibility,
	getEffectiveVisible = computed,
	setTempHide = setTempHide,
	setTempHideSnapshot = setTempHideSnapshot,
	reset = reset,
}