local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal
local React = require(parent.React)
local EditProfileBackground = require(parent.EditProfileBackground)

local function createInspectAvatarHeroStore()
	local sessionScopedSignal, fn = createSessionScopedSignal({})
	local sessionScopedSignal2, fn2 = createSessionScopedSignal({})

	local function setScene(key: string, scene)
		local result = sessionScopedSignal(false)
		if result[key] == scene then
			return
		end
		local clone = table.clone(result)
		clone[key] = scene
		fn(clone)
	end

	local function clearScene(key: string, p)
		local result = sessionScopedSignal(false)
		if result[key] ~= p then
			return
		end
		local clone = table.clone(result)
		clone[key] = nil
		fn(clone)
	end

	local function setChromeFade(key: string, chromeFade)
		local result = sessionScopedSignal2(false)
		if result[key] == chromeFade then
			return
		end
		local clone = table.clone(result)
		clone[key] = chromeFade
		fn2(clone)
	end

	local function reset()
		fn({})
		fn2({})
	end

	return {
		getScenes = sessionScopedSignal,
		setScene = setScene,
		clearScene = clearScene,
		getChromeFades = sessionScopedSignal2,
		setChromeFade = setChromeFade,
		reset = reset,
	}
end

return createInspectAvatarHeroStore