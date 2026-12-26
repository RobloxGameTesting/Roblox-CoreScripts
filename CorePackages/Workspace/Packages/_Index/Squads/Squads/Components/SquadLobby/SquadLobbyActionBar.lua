local Squads = script:FindFirstAncestor("Squads")
local AppStorageService = game:GetService("AppStorageService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local parent = Squads.Parent
local CrossExperience = require(parent.CrossExperience)
local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SocialCommon = require(parent.SocialCommon)
local UIBlox = require(parent.UIBlox)
local VoiceChat = require(parent.VoiceChat)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local Constants = require(Squads.Common.Constants)
local dependencies = require(Squads.dependencies)
local SquadPartySheetActionEnum = require(Squads.Enums.SquadPartySheetActionEnum)
local FFlagSquadLobbyActionBarFixMicLevelRerender = require(Squads.Flags.FFlagSquadLobbyActionBarFixMicLevelRerender)

local SharedFlags = dependencies.SharedFlags

local squadCoordinationExperienceJoinExperimentation = dependencies.SocialExperiments.SquadCoordinationExperienceJoinExperimentation
local SquadLobbySessionProvider = require(parent.SquadsCore.SquadSessionProvider).SquadLobbySessionProvider
local Enums = require(parent.SquadsCore.Enums)
local SquadState = Enums.SquadState
local leaveSquad = require(parent.SquadsCore.Thunks).leaveSquad
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId
local useCurrentSquadSelector = dependencies.Hooks.useCurrentSquadSelector
local useDispatch = dependencies.Hooks.useDispatch
local useLocalization = dependencies.Hooks.useLocalization

local Badge = Foundation.Badge
local BadgeVariant = Foundation.Enums.BadgeVariant
local useTokens = Foundation.Hooks.useTokens

local useLastInputMethod = FocusNavigationUtils.useLastInputMethod

local ExternalEventConnection = RoactUtils.ExternalEventConnection

local EventNames = require(parent.SquadsCore.EventNames)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local InputUtilities = SocialCommon.Utils.InputUtilities

local SessionType = RobloxAppSessionization.SessionType

local ControlState = UIBlox.Core.Control.Enum.ControlState
local withHoverTooltip = UIBlox.App.Dialog.TooltipV2.withHoverTooltip
local withTooltip = UIBlox.App.Dialog.TooltipV2.withTooltip

local useParticipant = CrossExperienceVoice.Hooks.useParticipant
local useParticipants = CrossExperienceVoice.Hooks.useParticipants
local useIsVoiceConnected = CrossExperienceVoice.Hooks.useIsVoiceConnected
local useIsVoiceFocused = CrossExperienceVoice.Hooks.useIsVoiceFocused
local useIsVoiceDisconnected = CrossExperienceVoice.Hooks.useIsVoiceDisconnected
local useBackgroundExperience = CrossExperienceVoice.Hooks.useBackgroundExperience
local useIsActiveParticipant = CrossExperienceVoice.Hooks.useIsActiveParticipant
local useIsParticipantMuted = CrossExperienceVoice.Hooks.useIsParticipantMuted
local useVoiceStatus = CrossExperienceVoice.Hooks.useVoiceStatus
local CrossExperienceVoiceManager = CrossExperienceVoice.CrossExperienceVoiceManager
local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice
local defineFastFlag = game:DefineFastFlag("EnableCrossExpVoiceDebug", false)
local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)
local audioFocusManagement = game:GetEngineFeature("AudioFocusManagement")

local defineFastString = game:DefineFastString("SquadExperiencePickerTooltipSeenStorageValue", "True")

local FFlagPartyDevAPIToRespectThirdPartySettingsEnabled = SharedFlags.FFlagPartyDevAPIToRespectThirdPartySettingsEnabled

local text = squadCoordinationExperienceJoinExperimentation.getIsSearchIconOnExpPickerEnabled() and "size-800-800"
	or "size-600-600"

local names = {
	["icons/menu/platformChatOff"] = "speech-bubble-align-center",
	["icons/common/play"] = "play-large",
	["icons/common/search"] = "magnifying-glass",
	["icons/navigation/close"] = "x",
	["icons/controls/headphone"] = "headphones",
	["icons/actions/truncationCollapse_small"] = "chevron-large-up",
	["icons/status/player/developer"] = "hammer-code",
}

local image = squadCoordinationExperienceJoinExperimentation.getIsSearchIconOnExpPickerEnabled()
	and "icons/common/search"
	or "icons/common/play"

local function getTooltipWasShownFromAppStorage(ftuxAppStorageKey): boolean -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return AppStorageService:GetItem(ftuxAppStorageKey)
	end)

	if not success or result == nil then
		return false
	end

	return result == defineFastString
end

local function setTooltipWasShownFromAppStorage(ftuxAppStorageKey) -- 1 equivalent call inferred from this helper
	pcall(function()
		AppStorageService:SetItem(ftuxAppStorageKey, defineFastString)
		AppStorageService:Flush()
	end)
end

local function fn(data)
	local state, setState = React.useBinding(ControlState.Initialize)
	local tokens = useTokens()
	local lastInputMethod = useLastInputMethod()

	local v = { headerText = data.tooltipText }

	local state2, setState2 = React.useState(false)

	React.useEffect(function()
		if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then
			if
				data.enableFirstTimeTooltip
				and data.showFtuxCustomConditionsMet
				and (data.currentHoveredButton == "" or data.currentHoveredButton == data.triggerPointName)
				and not getTooltipWasShownFromAppStorage(data.ftuxAppStorageKey) -- inferred equivalent call
			then
				setTooltipWasShownFromAppStorage(data.ftuxAppStorageKey) -- inferred equivalent call

				if data.currentHoveredButton == "" then
					setState2(true)
				end
			elseif
				not data.enableFirstTimeTooltip
				or data.currentHoveredButton ~= "" and data.currentHoveredButton ~= data.triggerPointName
			then
				setState2(false)
			end
		end
	end, {
		data.currentHoveredButton,
		data.enableFirstTimeTooltip,
		data.ftuxAppStorageKey,
		data.showFtuxCustomConditionsMet,
		data.triggerPointName,
	})

	local callback = React.useCallback(function(p)
		if InputUtilities.isActivationInput(p) or lastInputMethod == "Gamepad" then
			setState2(false)
		end
	end, { lastInputMethod })

	local v2 = {
		DisplayOrder = 6,
		disabled = false,
		guiTarget = CoreGui,
		active =
			if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then state2 else nil,

		triggerPointName = data.triggerPointName,
	}

	local function fn2(p, p2, callback2)
		local onStateChanged = React.useCallback(function(p)
			local controlState = ControlState.fromRawValue(p)

			if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then
				if controlState == ControlState.Hover then
					data.onHoverCalled(data.triggerPointName)
				elseif controlState == ControlState.Default then
					data.onHoverCalled("")
				end
			end

			if callback2 then
				callback2(state:getValue(), controlState)
			end
			setState(controlState)
		end, { state, data.onHoverCalled, data.triggerPointName, setState })

		local callback3 = React.useCallback(function()
			if data.onActivated then
				data.onActivated(state2)
			end
		end, { state2, data.onActivated })

		return React.createElement("Frame", {
			AutomaticSize = data.automaticSize,
			LayoutOrder = data.layoutOrder,
			Size = UDim2.fromOffset(40, 40),
			BackgroundTransparency = 1,
			[React.Change.AbsolutePosition] = p,
			[React.Change.AbsoluteSize] = p2,
		}, {
			InputEndedConnection = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() and state2
				then React.createElement(ExternalEventConnection, {
					event = UserInputService.InputEnded,
					callback = callback,
				})
				else nil,
			React.createElement(Foundation.View, {
				Size = UDim2.fromScale(1, 1),
				backgroundStyle = data.backgroundStyle,
				cornerRadius = UDim.new(0, tokens.Radius.Circle),
				isDisabled = data.isDisabled,
				onActivated = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
					then callback3
					else data.onActivated,
				onStateChanged = onStateChanged,
			}, data.children),
		})
	end

	local function fn3(p)
		return fn2(p, p, nil)
	end

	local function fn4(p, callback)
		return fn2(p, p, callback)
	end

	if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() and state2 then
		return (withTooltip(v, v2, fn3))
	end
	return (withHoverTooltip(v, v2, fn4))
end

local function tagToSize(tokens) -- 1 equivalent call inferred from this helper
	return {
		["size-600-600"] = tokens.Size.Size_600,
		["size-800-800"] = tokens.Size.Size_800,
	}
end

local function renderStandardImage(contentmuted, image, key, tokens, testId: string?)
	local name = names[image]
	if name then
		local sizes = tagToSize(tokens) -- inferred equivalent call
		return React.createElement(Foundation.Icon, {
			name = name,
			style = if contentmuted then tokens.Color.Content.Muted else tokens.Color.Content.Emphasis,
			size = sizes[key] or sizes["size-600-600"],
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			testId = testId,
		})
	end
	return React.createElement(Foundation.Image, {
		Image = image,
		tag = {
			["content-emphasis"] = not contentmuted,
			["content-muted"] = contentmuted,
			["anchor-center-center position-center-center " .. key] = true,
		},
		testId = testId,
	})
end

local function getLoadingIndicatorIcon(tokens, participant, isVoiceConnected: boolean?, flag: boolean?, state: number?)
	local text = tokens.Config.ColorMode.IsLight == "true" and "MicDark" or "MicLight"

	if not isVoiceConnected or not participant or participant.isMuted then
		return VoiceChat.Utils.GetIcon("Muted", text)
	end
	if flag then
		return VoiceChat.Utils.GetIcon("Unmuted", text, state)
	end
	return VoiceChat.Utils.GetIcon("Unmuted0", text)
end

local function renderToggleAudioFocusButton(tokens, tooltipText, onActivated, state, callback)
	return React.createElement(fn, {
		automaticSize = Enum.AutomaticSize.X,
		currentHoveredButton =
			if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then state else nil,

		enableFirstTimeTooltip =
			if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then false else nil,

		ftuxAppStorageKey = squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() and ""
			or nil,
		isDisabled = false,
		layoutOrder = 0,

		onActivated = onActivated,
		onHoverCalled = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
			then callback
			else nil,

		showFtuxCustomConditionsMet =
			if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then false else nil,

		tooltipText = tooltipText,
		triggerPointName = "ToggleAudioFocusButton",
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, tokens.Padding.Small),
			PaddingRight = UDim.new(0, tokens.Padding.Small),
		}),
		ToggleFocusButtonIcon = React.createElement(Foundation.Image, {
			Image = "icons/controls/headphone",
			tag = "anchor-center-center position-center-center size-900 content-emphasis",
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-action-bar--audio-focus-button--icon"
				or nil,
		}),
		CaretIcon = React.createElement(Foundation.Image, {
			Image = "icons/actions/truncationCollapse_small",
			tag = "anchor-center-center position-center-center size-300-300 content-emphasis",
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-action-bar--audio-focus-button--caret"
				or nil,
		}),
	})
end

local function SquadLobbyActionBar(props)
	local dispatch = useDispatch()
	local localization = useLocalization({
		audioText = "Feature.Squads.Label.Audio",
		findExperiencesText = squadCoordinationExperienceJoinExperimentation.getIsNewTooltipCopyEnabled()
			and "Feature.Squads.Label.FindExperiencesPlayTogether"
			or "Feature.Squads.Label.FindExperiences",
		leavePartyText = "Feature.Squads.Label.LeaveParty",
		muteMicText = "Feature.Squads.Label.MuteMic",
		unmuteMicText = "Feature.Squads.Label.UnmuteMic",
		viewChatText = "Feature.Squads.Label.ViewChat",
	})

	local tokens = useTokens()

	local parentChannelId = useCurrentSquadParentChannelId()
	local currentSquadSelector = useCurrentSquadSelector()

	local voiceStatus = useVoiceStatus()

	local state, setState = React.useState("")

	local callback = React.useCallback(function(p)
		setState(p)
	end, {})

	local len = if currentSquadSelector and currentSquadSelector.members then #currentSquadSelector.members else 0

	local callback2 = React.useCallback(function(p)
		return p.getCanUsePlatformChat()
	end, {})
	local appPolicy = useAppPolicy(callback2)

	local name = React.useMemo(function()
		return HttpService:GenerateGUID()
	end, {})

	local context = if squadCoordinationExperienceJoinExperimentation.getIsSquadLobbySessionEnabled()
		then React.useContext(SquadLobbySessionProvider.Context)
		else nil

	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local v = not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or squadExternalContract.useIsChatEnabled()

	local onActivated = React.useCallback(function(isFtuxTooltipShown)
		squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
			parentChannelId = parentChannelId,
			actionType = SquadPartySheetActionEnum.ChatButtonClicked,
			isFtuxTooltipShown = isFtuxTooltipShown,
			voiceStatus = voiceStatus,
		})
		if parentChannelId and parentChannelId ~= "" and props.navigateToChat then
			props.navigateToChat(parentChannelId)
		else
			props.navigateAwayFromSquad()
		end
	end, {
		props.navigateAwayFromSquad,
		props.navigateToChat,
		parentChannelId,
		squadExternalContract.fireSquadAnalytics,
		voiceStatus,
	})

	local onActivated2 = React.useCallback(function(isFtuxTooltipShown)
		if squadCoordinationExperienceJoinExperimentation.getIsSquadLobbySessionEnabled() then
			context.updateMetadata(
				SessionType.Metadata.SquadLobbyPage.ExperiencePickerUuid,
				HttpService:GenerateGUID(false)
			)
		end
		squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
			parentChannelId = parentChannelId,
			actionType = SquadPartySheetActionEnum.PickExperienceButtonClicked,
			isFtuxTooltipShown = isFtuxTooltipShown,
			voiceStatus = voiceStatus,
		})

		if squadCoordinationExperienceJoinExperimentation.getShouldOpenSLPFromExpPickerEnabled() then
			squadExternalContract.showSearchOverlay(dispatch)
		else
			props.navigateToHomePage()
		end
	end, {
		parentChannelId,
		props.navigateToHomePage,
		squadExternalContract.fireSquadAnalytics,
		if squadCoordinationExperienceJoinExperimentation.getShouldOpenSLPFromExpPickerEnabled() then dispatch else nil,
		if squadCoordinationExperienceJoinExperimentation.getShouldOpenSLPFromExpPickerEnabled()
			then squadExternalContract.showSearchOverlay
			else nil,

		if squadCoordinationExperienceJoinExperimentation.getIsSquadLobbySessionEnabled()
			then context.updateMetadata
			else nil,

		voiceStatus,
	})

	local onActivated3 = React.useCallback(function(isFtuxTooltipShown)
		squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
			parentChannelId = parentChannelId,
			actionType = SquadPartySheetActionEnum.EndCallButtonClicked,
			isFtuxTooltipShown = isFtuxTooltipShown,
			voiceStatus = voiceStatus,
		})

		dispatch(
			leaveSquad(
				nil,
				squadExternalContract.setSquadPrompt,
				function()
					props.navigateAwayFromSquad()
				end,
				squadExternalContract.squadLocation,
				not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or v
			)
		)
	end, {
		dispatch,
		props.navigateAwayFromSquad,
		parentChannelId,
		squadExternalContract.fireSquadAnalytics,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.squadLocation,
		if FFlagPartyDevAPIToRespectThirdPartySettingsEnabled then v else nil,
		voiceStatus,
	})

	local isDisabled = props.squadState ~= SquadState.Active

	local element = React.useMemo(function()
		local testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-action-bar--chat-button--icon"
			or nil
		return React.createElement(fn, {
			currentHoveredButton = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then state
				else nil,

			enableFirstTimeTooltip = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then false
				else nil,

			ftuxAppStorageKey = squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				and ""
				or nil,

			isDisabled = isDisabled,
			layoutOrder = 2,
			onActivated = onActivated,
			onHoverCalled = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then callback
				else nil,

			showFtuxCustomConditionsMet = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then false
				else nil,

			tooltipText = localization.viewChatText,
			triggerPointName = "ChatButton",
		}, {
			UnreadMessagesBadge = if props.hasUnreadMessages
				then React.createElement(Badge, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(1, -tokens.Size.Size_250, 0, tokens.Size.Size_250),
					variant = BadgeVariant.Alert,
					testId = FFlagSquadsEnableFoundationTestIds
						and "--social-squad-lobby-action-bar--chat-button--unread-badge"
						or nil,
				})
				else nil,
			renderStandardImage(isDisabled, "icons/menu/platformChatOff", "size-800-800", tokens, testId),
		})
	end, {
		if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then state else nil,

		tokens,
		isDisabled,
		localization.viewChatText,
		onActivated,
		if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then callback else nil,

		props.hasUnreadMessages,
	})

	local pickExperienceButton = React.useMemo(function()
		local testId = FFlagSquadsEnableFoundationTestIds
			and "--social-squad-lobby-action-bar--pick-experience-button--icon"
			or nil

		if props.isInExperience then
			return nil
		end
		return (React.createElement(fn, {
			currentHoveredButton = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then state
				else nil,

			enableFirstTimeTooltip = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then true
				else nil,

			ftuxAppStorageKey = squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				and "SquadExperiencePickerTooltipSeen"
				or nil,

			isDisabled = isDisabled,
			layoutOrder = 3,
			onActivated = onActivated2,
			onHoverCalled = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then callback
				else nil,

			showFtuxCustomConditionsMet = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then len >= 2
				else nil,

			tooltipText = localization.findExperiencesText,
			triggerPointName = "PickExperienceButton",
		}, renderStandardImage(isDisabled, image, text, tokens, testId)))
	end, {
		if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then state else nil,

		tokens,
		isDisabled,
		localization.findExperiencesText,
		if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then len else nil,

		if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then callback else nil,

		props.isInExperience,
		props.navigateToHomePage,
	})

	local endCallButton = React.useMemo(function()
		local backgroundStyle = if isDisabled then tokens.Color.ActionStandard.Background else tokens.Color.System.Alert
		local testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-action-bar--end-call-button--icon"
			or nil
		return React.createElement(fn, {
			backgroundStyle = backgroundStyle,
			currentHoveredButton = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then state
				else nil,

			enableFirstTimeTooltip = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then false
				else nil,

			ftuxAppStorageKey = squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				and ""
				or nil,

			isDisabled = isDisabled,
			layoutOrder = 4,
			onActivated = onActivated3,
			onHoverCalled = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then callback
				else nil,

			showFtuxCustomConditionsMet = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then false
				else nil,

			tooltipText = localization.leavePartyText,
			triggerPointName = "EndCallButton",
		}, renderStandardImage(isDisabled, "icons/navigation/close", "size-600-600", tokens, testId))
	end, {
		if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then state else nil,

		tokens,
		isDisabled,
		localization.leavePartyText,
		onActivated3,
		if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then callback else nil,
	})

	local toggleAudioFocusButton
	local debugVoiceButton
	local toggleMicButton
	if GetFFlagEnableCrossExpVoice() then
		local localUserId = tonumber(useLocalUserId()) or -1
		local ref = React.useRef(0)
		local backgroundExperience = useBackgroundExperience()
		local participant = useParticipant(localUserId)
		local isVoiceConnected = useIsVoiceConnected()
		local isVoiceDisconnected = useIsVoiceDisconnected()
		local isVoiceFocused = useIsVoiceFocused() or props.forceIsVoiceFocused
		local participants = useParticipants()
		local isActiveParticipant = useIsActiveParticipant(localUserId)

		local v2
		if FFlagSquadLobbyActionBarFixMicLevelRerender then
			v2 = useIsParticipantMuted(localUserId) == true
		end

		local state2, setState2 = React.useState(0)
		local audioFocusManagement2 = audioFocusManagement

		local onActivated4 = React.useCallback(function(_)
			print("----------- CEV FOREGROUND -----------")
			print("Experience info", HttpService:JSONEncode(backgroundExperience))
			print("Current Voice Participant", HttpService:JSONEncode(participant))
			print("Squads Store Participants", HttpService:JSONEncode(participants or {}))
			print("--------------------------------------")
			CrossExperienceVoiceManager.default:dumpDebugData()
		end, { participants, participant })

		local onActivated5 = React.useCallback(function(_)
			if participant then
				if participant.isMuted then
					CrossExperienceVoiceManager.default:unmuteVoiceParticipant(participant.userId)
				else
					CrossExperienceVoiceManager.default:muteVoiceParticipant(participant.userId)
				end
			end
		end, { participant })

		local v3 = not isDisabled
			and isVoiceConnected
			and participant ~= nil
			and not participant.isMuted
			and isActiveParticipant == true

		React.useEffect(
			function()
				if FFlagSquadLobbyActionBarFixMicLevelRerender and not v3 then
					return nil
				end
				local renderStepService = props.renderStepService or RunService
				renderStepService:BindToRenderStep(name, 1, function()
					if ref.current > 3 then
						setState2(math.random())
						ref.current = 0
					else
						ref.current += 1
					end
				end)

				return function()
					renderStepService:UnbindFromRenderStep(name)
				end
			end,
			if FFlagSquadLobbyActionBarFixMicLevelRerender then { v3, props.renderStepService } else { props.renderStepService }
		)

		toggleAudioFocusButton = React.useMemo(function()
			if not isDisabled and audioFocusManagement2 and isVoiceConnected then
				return renderToggleAudioFocusButton(
					tokens,
					localization.audioText,
					props.toggleVoiceChatMenu,
					state,
					callback
				)
			end
			return nil
		end, {
			tokens,
			audioFocusManagement2,
			state,
			isDisabled,
			isVoiceConnected,
			localization.audioText,
			callback,
			props.toggleVoiceChatMenu,
		})

		if defineFastFlag then
			debugVoiceButton = React.useMemo(function()
				local testId = FFlagSquadsEnableFoundationTestIds
					and "--social-squad-lobby-action-bar--debug-voice-button--icon"
					or nil
				return React.createElement(
					fn,
					{
						currentHoveredButton = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
							then state
							else nil,

						enableFirstTimeTooltip = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
							then false
							else nil,

						ftuxAppStorageKey = squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
							and ""
							or nil,

						isDisabled = isDisabled,
						layoutOrder = 5,
						onActivated = onActivated4,
						onHoverCalled = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
							then callback
							else nil,

						showFtuxCustomConditionsMet = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
							then false
							else nil,
						tooltipText = "Debug voice",
						triggerPointName = "DebugVoiceButton",
					},
					renderStandardImage(isDisabled, "icons/status/player/developer", "size-600-600", tokens, testId)
				)
			end, {
				if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
					then state
					else nil,

				tokens,
				isDisabled,
				onActivated4,
				if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then callback else nil,
			})
		end

		local loadingIndicatorIcon = React.useMemo(function()
			return getLoadingIndicatorIcon(
				tokens,
				participant,
				isVoiceConnected,
				not isDisabled and isActiveParticipant,
				state2
			)
		end, {
			isActiveParticipant,
			isDisabled,
			isVoiceConnected,
			state2,
			participant,
			tokens,
			if FFlagSquadLobbyActionBarFixMicLevelRerender then v2 else nil,
		})

		toggleMicButton = React.useMemo(function()
			if isVoiceDisconnected then
				return nil
			end
			if isDisabled or not audioFocusManagement or isVoiceFocused then
				local isDisabled2 = not isVoiceConnected or participant == nil or isDisabled
				local v = not isVoiceConnected or not participant or participant.isMuted
				local testId = FFlagSquadsEnableFoundationTestIds
					and "--social-squad-lobby-action-bar--mic-button--icon"
					or nil
				return React.createElement(fn, {
					currentHoveredButton = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
						then state
						else nil,

					enableFirstTimeTooltip = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
						then false
						else nil,

					ftuxAppStorageKey = squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
						and ""
						or nil,

					isDisabled = isDisabled2,
					layoutOrder = 1,
					onActivated = onActivated5,
					onHoverCalled = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
						then callback
						else nil,

					showFtuxCustomConditionsMet = if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
						then false
						else nil,

					tooltipText = if v then localization.unmuteMicText else localization.muteMicText,
					triggerPointName = "ToggleMicButton",
				}, renderStandardImage(isDisabled2, loadingIndicatorIcon, "size-800-800", tokens, testId))
			end
			return nil
		end, {
			if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled() then state else nil,

			tokens,
			loadingIndicatorIcon,
			isDisabled,
			isVoiceFocused,
			isVoiceConnected,
			localization.muteMicText,
			localization.unmuteMicText,
			if squadCoordinationExperienceJoinExperimentation.getShouldShowFTUXOnExpPickerEnabled()
				then callback
				else nil,

			onActivated5,
			participant,
			isVoiceDisconnected,
			if FFlagSquadLobbyActionBarFixMicLevelRerender then v2 else nil,
		})
	end

	return React.createElement(Foundation.View, {
		AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		Size = UDim2.fromOffset(0, Constants.SQUAD_LOBBY_ACTION_BAR_HEIGHT),
		backgroundStyle = tokens.Color.OverMedia.OverMedia_0,
		cornerRadius = UDim.new(0, tokens.Radius.Circle),
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, tokens.Gap.Large),
			SortOrder = Enum.SortOrder.LayoutOrder,
		},
		padding = tokens.Padding.Small,
		testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-action-bar" or nil,
	}, {
		ToggleAudioFocusButton = toggleAudioFocusButton,
		ToggleMicButton = toggleMicButton,
		ChatButton = if appPolicy then element else nil,
		PickExperienceButton = pickExperienceButton,
		EndCallButton = endCallButton,
		DebugVoiceButton = debugVoiceButton,
	})
end

return SquadLobbyActionBar