local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local VOICE_STATE = require(parent.VoiceChat).Constants.VOICE_STATE

local function createVoiceStore()
	local signal, fn = createSignal({})

	local dict = {}

	local function getKey(p): string -- 5 equivalent calls inferred from this helper
		return tostring(p)
	end

	local function getOrCreateVoiceState(p)
		local key = getKey(p) -- inferred equivalent call
		if not dict[key] then
			dict[key] = createComputed(function(p)
				local result = signal(p)
				return result[key]
			end)
		end
		return dict[key]
	end

	local function handleVoiceParticipantAdded(player)
		local key = getKey(player) -- inferred equivalent call
		fn(function(p)
			local clone = table.clone(p)
			clone[key] = clone[key] or VOICE_STATE.HIDDEN

			return clone
		end)
	end

	local function handleVoiceParticipantRemoved(callback)
		local key = getKey(callback) -- inferred equivalent call
		fn(function(p)
			if dict[key] then
				dict[key] = nil
			end
			local clone = table.clone(p)
			clone[key] = nil
			return clone
		end)
	end

	local function handleVoiceParticipantsChanged(items)
		fn(function(p)
			local clone = table.clone(p)
			for k, item in items do
				local v = VOICE_STATE.INACTIVE
				if not item.subscriptionCompleted then
					v = VOICE_STATE.CONNECTING
				elseif item.isMutedLocally then
					v = VOICE_STATE.LOCAL_MUTED
				elseif item.isMuted then
					v = VOICE_STATE.MUTED
				elseif item.isSignalActive then
					v = VOICE_STATE.TALKING
				end
				clone[getKey(k)] = v -- inferred equivalent call
			end
			return clone
		end)
	end

	local function handleVoiceStateChanged(p, p2: string?)
		local key = getKey(p) -- inferred equivalent call
		fn(function(dict)
			if dict[key] then
				local clone = table.clone(dict)
				clone[key] = p2
				return clone
			end
			return dict
		end)
	end

	return {
		getOrCreateVoiceState = getOrCreateVoiceState,
		getVoiceParticipants = signal,
		handleVoiceParticipantAdded = handleVoiceParticipantAdded,
		handleVoiceParticipantRemoved = handleVoiceParticipantRemoved,
		handleVoiceParticipantsChanged = handleVoiceParticipantsChanged,
		handleVoiceStateChanged = handleVoiceStateChanged,
	}
end

return createVoiceStore