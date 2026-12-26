local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local context = React.createContext(nil)

local function createVoiceSpeakingStore()
	local signal, fn = Signals.createSignal({})
	local dict = {}
	local nows = {}

	local function pruneCache() -- 1 equivalent call inferred from this helper
		local now = os.clock()
		for k, now2 in nows do
			if now - now2 > 300 then
				dict[k] = nil
				nows[k] = nil
			end
		end
	end

	local function getIsSpeaking(key: string)
		nows[key] = os.clock()
		if not dict[key] then
			dict[key] = Signals.createComputed(function(p): boolean
				local result = signal(p)
				return result[key] == true
			end)
		end
		return dict[key]
	end

	local function setParticipants(participants)
		pruneCache() -- inferred equivalent call
		fn(participants)
	end

	return {
		getIsSpeaking = getIsSpeaking,
		setParticipants = setParticipants,
	}
end

local function buildParticipantsMap(items)
	local participantsMap = {}
	for k, item in pairs(items) do
		participantsMap[tostring(k)] = item.isSignalActive == true
	end
	return participantsMap
end

local function useVoiceSpeakingStore()
	local context2 = React.useContext(context)

	local ref = React.useRef(nil)
	if not ref.current then
		ref.current = createVoiceSpeakingStore()
	end
	local current = ref.current

	React.useEffect(function()
		if not context2 then
			return
		end

		if context2.participants then
			current.setParticipants(buildParticipantsMap(context2.participants))
		end

		local eventConnection = context2.participantsUpdate.Event:Connect(function(items)
			current.setParticipants(buildParticipantsMap(items))
		end)

		return function()
			eventConnection:Disconnect()
		end
	end, { context2, current.setParticipants })

	return current
end

return {
	useVoiceSpeakingStore = useVoiceSpeakingStore,
	createVoiceSpeakingStore = createVoiceSpeakingStore,
	VoiceChatServiceManagerContext = context,
}