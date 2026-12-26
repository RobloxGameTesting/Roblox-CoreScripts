local Players = game:GetService("Players")
local ThirdPartyUserService = game:GetService("ThirdPartyUserService")
local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local useCurrentSquadMember = require(script.Parent.useCurrentSquadMember)
local useIsLocalPlayerPartyVoiceEligible = require(script.Parent.useIsLocalPlayerPartyVoiceEligible)
local useIsCurrentSquadPartyVoiceEligible = require(script.Parent.useIsCurrentSquadPartyVoiceEligible)

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local SquadPromptType = require(SquadsCore.Enums.SquadPromptType)
local displayEuConsentPrompt = require(SquadsCore.Utils.displayEuConsentPrompt)
local getTableAppStorageKey = require(SquadsCore.Utils.appStorageAccess).getTableAppStorageKey
local useCurrentSquadId = require(SquadsCore.Hooks.useCurrentSquadId)

local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local LuauPolyfill = require(parent.LuauPolyfill)
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore
local SharedFlags = require(parent.SharedFlags)
local getFFlagEnableCrossExpVoiceMemoryCheck = SharedFlags.getFFlagEnableCrossExpVoiceMemoryCheck
local FFlagEnableVoiceEuConsentPrompt = SharedFlags.FFlagEnableVoiceEuConsentPrompt

local clearInterval = LuauPolyfill.clearInterval
local setInterval = LuauPolyfill.setInterval

local default = CrossExperienceVoice.CrossExperienceVoiceManager.default
local useIsBackgroundDMActive = CrossExperienceVoice.Hooks.useIsBackgroundDMActive
local useIsVoiceRetriableError = CrossExperienceVoice.Hooks.useIsVoiceRetriableError

local SQUAD_VOICE_EU_MODAL_CONSENT_GIVEN_KEY = require(SquadsCore.Common.Constants).SQUAD_VOICE_EU_MODAL_CONSENT_GIVEN_KEY
local SQUAD_VOICE_EU_MODAL_SEEN_KEY = require(SquadsCore.Common.Constants).SQUAD_VOICE_EU_MODAL_SEEN_KEY

local defineFastFlag = game:DefineFastFlag("EnableDisconnectPartyVoiceIfNeeded", false)
local defineFastFlag2 = game:DefineFastFlag("EnablePartyVoiceRestrictionStatus", false)
local defineFastInt = game:DefineFastInt("PartyVoiceRestrictionStatusMaxAttempts", 10)

function useCrossExperienceVoiceConnector()
	local userId = Players and Players.LocalPlayer and Players.LocalPlayer.UserId or 0
	local currentSquadId = useCurrentSquadId() or ""
	local currentSquadMember = useCurrentSquadMember(userId)
	local dispatch = useDispatch()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local store = useStore()
	local ref = React.useRef(nil)

	local isCurrentSquadPartyVoiceEligible = useIsCurrentSquadPartyVoiceEligible()
	local isBackgroundDMActive = useIsBackgroundDMActive()

	local isLocalPlayerPartyVoiceEligible, v = useIsLocalPlayerPartyVoiceEligible()

	local isVoiceRetriableError = useIsVoiceRetriableError()
	local state, setState
	if defineFastFlag2 then
		state, setState = React.useState(
			if ThirdPartyUserService and ThirdPartyUserService:IsChatRestrictionSupported() then ThirdPartyUserService:GetVoiceChatRestrictionStatus() else Enum.ChatRestrictionStatus.NotRestricted
		)
	end
	local state2, setState2 = React.useState(false)

	local v2 = currentSquadId
		and currentSquadId ~= ""
		and currentSquadMember
		and not isBackgroundDMActive
		and isCurrentSquadPartyVoiceEligible
		and isLocalPlayerPartyVoiceEligible
		and not isVoiceRetriableError
	if v2 then
		if defineFastFlag2 then
			v2 = state == Enum.ChatRestrictionStatus.NotRestricted
		else
			v2 = true
		end
	end

	local v3 = if defineFastFlag
		then (not currentSquadId or currentSquadId == "" or not currentSquadMember or isCurrentSquadPartyVoiceEligible == false or not v and not isLocalPlayerPartyVoiceEligible or isVoiceRetriableError) and isBackgroundDMActive
		else false

	if defineFastFlag2 then
		React.useEffect(function()
			if state ~= Enum.ChatRestrictionStatus.Unknown then
				return
			end

			if not ThirdPartyUserService or not ThirdPartyUserService:IsChatRestrictionSupported() then
				setState(Enum.ChatRestrictionStatus.NotRestricted)
				return
			end

			local count = 0
			local function fn() -- 1 equivalent call inferred from this helper
				count += 1
				local voiceChatRestrictionStatus = ThirdPartyUserService:GetVoiceChatRestrictionStatus()

				if
					voiceChatRestrictionStatus == Enum.ChatRestrictionStatus.NotRestricted
					or voiceChatRestrictionStatus == Enum.ChatRestrictionStatus.Restricted
				then
					setState(voiceChatRestrictionStatus)
				elseif count >= defineFastInt then
					setState(Enum.ChatRestrictionStatus.Restricted)
				end
			end

			local result = setInterval(fn, 4000)
			fn() -- inferred equivalent call

			return function()
				clearInterval(result)
			end
		end, { state })
	end

	React.useEffect(function()
		if
			FFlagEnableVoiceEuConsentPrompt
			and v2
			and getTableAppStorageKey(SQUAD_VOICE_EU_MODAL_CONSENT_GIVEN_KEY)[tostring(userId)]
		then
			setState2(true)
		end
	end, { userId, v2 })

	React.useEffect(function()
		if FFlagEnableVoiceEuConsentPrompt and v2 then
			local text = tostring(userId)
			local tableAppStorageKey = getTableAppStorageKey(SQUAD_VOICE_EU_MODAL_SEEN_KEY)
			if not tableAppStorageKey[text] then
				local tableAppStorageKey2 = getTableAppStorageKey(SQUAD_VOICE_EU_MODAL_CONSENT_GIVEN_KEY)
				dispatch(
					displayEuConsentPrompt(
						squadExternalContract.setSquadPrompt,
						text,
						tableAppStorageKey,
						tableAppStorageKey2
					)
				)
			end
		end
	end, {
		userId,
		displayEuConsentPrompt,
		v2,
		squadExternalContract.setSquadPrompt,
	})

	React.useEffect(function()
		if FFlagEnableVoiceEuConsentPrompt then
			local eventConnection = default.VoiceEuModalConsented.Event:Connect(
				function()
					setState2(true)
				end
			)
			return function()
				eventConnection:Disconnect()
			end
		end
		return function() end
	end, {})

	React.useEffect(function()
		if isBackgroundDMActive then
			default:setAsConnected()
		else
			default:setAsDisconnected()
		end
	end, { isBackgroundDMActive })

	local callback = React.useCallback(function(partyId: string, force: boolean?, shouldIgnoreMemoryWarning: boolean?)
		default:join({
			partyId = partyId,
			force = force,
			shouldIgnoreMemoryWarning = shouldIgnoreMemoryWarning,
		})
	end, {})

	React.useEffect(
		function()
			if not v2 or FFlagEnableVoiceEuConsentPrompt and not state2 then
				return
			end

			local result = default:performJoinFeasibilityCheck()

			if result then
				callback(currentSquadId)
			else
				squadExternalContract.setSquadPrompt(store, {
					hideCancelButton = false,
					promptType = SquadPromptType.JoinWithLowMemory,
					onConfirm = function() end,
					onCancel = function()
						callback(currentSquadId, true, true)
					end,
				})
			end
		end,
		{ v2, if FFlagEnableVoiceEuConsentPrompt then state2 else nil }
	)

	local callback2 = React.useCallback(function()
		default:leave()
	end, {})

	React.useEffect(function()
		if defineFastFlag and v3 then
			callback2()
		end
	end, { v3, callback2 })

	React.useEffect(function()
		if not getFFlagEnableCrossExpVoiceMemoryCheck() then
			return function() end
		end

		local function fn() -- 2 equivalent calls inferred from this helper
			if ref.current then
				ref.current:Disconnect()
				ref.current = nil
			end
		end

		ref.current = default.MemoryLow.Event:Connect(function()
			fn() -- inferred equivalent call

			squadExternalContract.setSquadPrompt(store, {
				hideCancelButton = false,
				promptType = SquadPromptType.DisconnectVoiceDueToLowMemory,
				onConfirm = function()
					callback2()
				end,
			})
		end)
		return function()
			fn() -- inferred equivalent call
		end
	end)

	return callback2
end

return useCrossExperienceVoiceConnector