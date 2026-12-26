local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

return function()
	local signal, fn = createSignal({})
	local signal2, fn2 = createSignal({})
	local signal3, fn3 = createSignal({})

	local function muteGlobalUsername(text: string)
		local text2 = string.lower(text)
		local clone = table.clone(signal(false))
		clone[text2] = true
		fn(clone)
	end

	local function unmuteGlobalUsername(text: string)
		local text2 = string.lower(text)
		local clone = table.clone(signal(false))
		clone[text2] = nil
		fn(clone)
	end

	local function muteGlobalDisplayName(text: string)
		local text2 = string.lower(text)
		local clone = table.clone(signal2(false))
		clone[text2] = true
		fn2(clone)
	end

	local function unmuteGlobalDisplayName(text: string)
		local text2 = string.lower(text)
		local clone = table.clone(signal2(false))
		clone[text2] = nil
		fn2(clone)
	end

	local function isUsernameMuted(text: string): boolean
		return signal(false)[string.lower(text)] == true
	end

	local function isDisplayNameMuted(text: string): boolean
		return signal2(false)[string.lower(text)] == true
	end

	local function muteGlobalUserId(p)
		local text = tostring(p)
		local clone = table.clone(signal3(false))
		clone[text] = true
		fn3(clone)
	end

	local function unmuteGlobalUserId(p)
		local text = tostring(p)
		local clone = table.clone(signal3(false))
		clone[text] = nil
		fn3(clone)
	end

	local function isUserIdMuted(p): boolean
		return signal3(false)[tostring(p)] == true
	end

	return {
		getMutedGlobalUsernames = signal,
		getMutedGlobalDisplayNames = signal2,
		getMutedGlobalUserIds = signal3,
		muteGlobalUsername = muteGlobalUsername,
		unmuteGlobalUsername = unmuteGlobalUsername,
		muteGlobalDisplayName = muteGlobalDisplayName,
		unmuteGlobalDisplayName = unmuteGlobalDisplayName,
		isUsernameMuted = isUsernameMuted,
		isDisplayNameMuted = isDisplayNameMuted,
		muteGlobalUserId = muteGlobalUserId,
		unmuteGlobalUserId = unmuteGlobalUserId,
		isUserIdMuted = isUserIdMuted,
	}
end