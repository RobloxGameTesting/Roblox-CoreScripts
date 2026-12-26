local SocialExperienceJoin = script:FindFirstAncestor("SocialExperienceJoin")
local parent = SocialExperienceJoin.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local computed = createComputed(function(_)
	local signal, fn = createSignal({})
	local signal2, fn2 = createSignal(nil)

	local function setPlayabilityEntry(key: string, playabilityEntry)
		if not key or key == "" then
			return
		end
		local result = signal(false)
		fn(Cryo.Dictionary.join(result, { [key] = playabilityEntry }))
	end

	local function setUserSettingsAction(userSettingsAction)
		fn2(userSettingsAction)
	end

	local function clearPlayabilityEntry(key: string)
		if not key or key == "" then
			return
		end
		local result = signal(false)
		if result[key] == nil then
			return
		end
		fn(Cryo.Dictionary.join(result, { [key] = Cryo.None }))
	end

	local function clearCache(key: string?)
		if key and key ~= "" then
			local result = signal(false)
			fn(Cryo.Dictionary.join(result, { [key] = Cryo.None }))
		else
			fn({})
		end
		fn2(nil)
	end

	return {
		getPlayabilityEntries = signal,
		getUserSettings = signal2,
		setPlayabilityEntry = setPlayabilityEntry,
		setUserSettings = setUserSettingsAction,
		clearPlayabilityEntry = clearPlayabilityEntry,
		clearCache = clearCache,
	}
end)

return {
	get = function()
		return computed(false)
	end,
}