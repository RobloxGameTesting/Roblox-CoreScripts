local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")

local Squads = script:FindFirstAncestor("Squads")

local parent = Squads.Parent
local CrossExperience = require(parent.CrossExperience)
local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local VoiceChat = require(parent.VoiceChat)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local useAppPolicy = UniversalAppPolicy.useAppPolicy

local dependencies = require(Squads.dependencies)

local React = dependencies.React
local Foundation = dependencies.Foundation
local SharedFlags = dependencies.SharedFlags

local default = CrossExperienceVoice.CrossExperienceVoiceManager.default
local VoiceStatus = CrossExperience.Utils.VoiceStatus
local VoiceStatusChanged = CrossExperience.Actions.VoiceStatusChanged
local useVoiceStatus = CrossExperienceVoice.Hooks.useVoiceStatus
local useLocalization = dependencies.Hooks.useLocalization
local useDispatch = dependencies.Hooks.useDispatch
local useTokens = Foundation.Hooks.useTokens
local useNavigation = dependencies.useNavigation
local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId
local useStore = dependencies.Hooks.useStore
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local getFFlagEnableCrossExpVoiceMemoryCheck = SharedFlags.getFFlagEnableCrossExpVoiceMemoryCheck
local FFlagEnableVoiceEuConsentPrompt = SharedFlags.FFlagEnableVoiceEuConsentPrompt
local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local useIsAnyOtherUserPartyVoiceEligible = require(Squads.Hooks.useIsAnyOtherUserPartyVoiceEligible)
local useIsLocalPlayerPartyVoiceEligible = require(parent.SquadsCore.Hooks).useIsLocalPlayerPartyVoiceEligible
local useIsCurrentSquadPartyVoiceEligible = require(parent.SquadsCore.Hooks).useIsCurrentSquadPartyVoiceEligible

local SQUAD_VOICE_EU_MODAL_CONSENT_GIVEN_KEY = require(parent.SquadsCore.Constants).SQUAD_VOICE_EU_MODAL_CONSENT_GIVEN_KEY
local SQUAD_VOICE_EU_MODAL_SEEN_KEY = require(parent.SquadsCore.Constants).SQUAD_VOICE_EU_MODAL_SEEN_KEY
local getTableAppStorageKey = require(parent.SquadsCore.appStorageAccess).getTableAppStorageKey
local displayEuConsentPrompt = require(parent.SquadsCore.displayEuConsentPrompt)

local url = game:DefineFastString("PartyVoiceBannerErrorUserNotEligibleURL", "")
local defineFastFlag = game:DefineFastFlag("DisallowSquadLobbyBannersInlineButtons", false)
local defineFastFlag2 = game:DefineFastFlag("DisablePartyVoiceEligibilityBanner", false)

function openWebview(errorButton: string, url: string)
	local json = HttpService:JSONEncode({
		title = if game:GetEngineFeature("SetWebViewTitle") then errorButton else nil,
		presentationStyle = 0,
		visible = true,
		url = url,
	})

	GuiService:BroadcastNotification(json, 20)
end

local function fn(props)
	local tokens = useTokens()
	local v = props.isButtonInline and not defineFastFlag

	local children = React.useMemo(function()
		local children = {
			React.createElement(Foundation.Text, {
				AutomaticSize = Enum.AutomaticSize.XY,
				backgroundStyle = tokens.Color.None,
				colorstyle = tokens.Color.Content.Emphasis,
				fontStyle = tokens.Typography.BodySmall,
				LayoutOrder = 1,
				Text = props.label,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.None,
				TextWrapped = true,
				testId = if FFlagSquadsEnableFoundationTestIds then `{props.testId}--label` else nil,
			}),
		}
		if props.sublabels then
			for i, text in ipairs(props.sublabels) do
				if text and text ~= "" then
					table.insert(
						children,
						React.createElement(Foundation.Text, {
							AutomaticSize = Enum.AutomaticSize.XY,
							backgroundStyle = tokens.Color.None,
							colorstyle = tokens.Color.Content.Emphasis,
							fontStyle = tokens.Typography.BodySmall,
							LayoutOrder = i + 1,
							Text = text,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Center,
							TextTruncate = Enum.TextTruncate.None,
							TextWrapped = true,
							RichText = true,
							testId = if FFlagSquadsEnableFoundationTestIds then `{props.testId}--sublabel-{i}` else nil,
						})
					)
				end
			end
		end

		return children
	end, { props.label, props.sublabels, props.testId })

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = tokens.Color.Surface.Surface_200.Color3,
		BackgroundTransparency = tokens.Color.Surface.Surface_200.Transparency,
		LayoutOrder = props.LayoutOrder,
	}, {
		UICorner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, tokens.Radius.Small),
		}),
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, tokens.Gap.XLarge),
			PaddingRight = UDim.new(0, tokens.Gap.XLarge),
			PaddingTop = UDim.new(0, tokens.Gap.Medium),
			PaddingBottom = UDim.new(0, tokens.Gap.Medium),
		}),
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = if v then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
			Padding = if v then UDim.new(0, tokens.Gap.XSmall) else UDim.new(0, tokens.Gap.Medium),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Wraps = not v,
			HorizontalFlex = if v then Enum.UIFlexAlignment.SpaceBetween else Enum.UIFlexAlignment.Fill,
			VerticalFlex = if v then Enum.UIFlexAlignment.Fill else Enum.UIFlexAlignment.None,
		}),
		TextFrame = React.createElement(Foundation.View, {
			tag = "col auto-xy gap-small wrap",
			LayoutOrder = 1,
			testId = props.testId,
		}, children),
		InlineButton = if props.onActivated and v
			then React.createElement(Foundation.Button, {
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.Y,
				text = props.buttonLabel,
				variant = Foundation.Enums.ButtonVariant.Link,
				onActivated = props.onActivated,
				testId = if FFlagSquadsEnableFoundationTestIds then `{props.testId}--button` else nil,
			})
			else nil,

		BottomButton = if props.onActivated and not v
			then React.createElement(Foundation.Button, {
				LayoutOrder = 2,
				text = props.buttonLabel,
				variant = Foundation.Enums.ButtonVariant.Standard,
				size = Foundation.Enums.ButtonSize.Small,
				onActivated = props.onActivated,
				fillBehavior = Foundation.Enums.FillBehavior.Fill,
				testId = if FFlagSquadsEnableFoundationTestIds then `{props.testId}--button` else nil,
			})
			else nil,
	})
end

local function fn2(guiObject)
	local localUserId = useLocalUserId()
	local dispatch = useDispatch()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local state, setState = React.useState(false)

	local tableAppStorageKey = getTableAppStorageKey(SQUAD_VOICE_EU_MODAL_SEEN_KEY)
	local tableAppStorageKey2 = getTableAppStorageKey(SQUAD_VOICE_EU_MODAL_CONSENT_GIVEN_KEY)

	React.useEffect(function()
		if tableAppStorageKey[tostring(localUserId)] and not tableAppStorageKey2[tostring(localUserId)] then
			setState(true)
		end
	end, { HttpService:JSONEncode(tableAppStorageKey), HttpService:JSONEncode(tableAppStorageKey2) })

	React.useEffect(function()
		local eventConnection = default.VoiceEuModalConsented.Event:Connect(function()
			setState(false)
		end)

		local eventConnection2 = default.VoiceEuModalRefused.Event:Connect(function()
			setState(true)
		end)
		return function()
			eventConnection:Disconnect()
			eventConnection2:Disconnect()
		end
	end, {})

	if state then
		return (React.createElement(fn, {
			LayoutOrder = guiObject.LayoutOrder,
			label = "Give consent to the voice recording policy in order to access voice chat.",
			buttonLabel = "Connect",
			isButtonInline = true,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-banner-eu-consent" or nil,
			onActivated = function()
				dispatch(
					displayEuConsentPrompt(
						squadExternalContract.setSquadPrompt,
						tostring(localUserId),
						tableAppStorageKey,
						tableAppStorageKey2
					)
				)
			end,
		}))
	end
	return nil
end

local function fn3(guiObject)
	local dispatch = useDispatch()
	local store = useStore()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local partyId = useCurrentSquadId() or ""
	local voiceStatus = useVoiceStatus()

	local flag = voiceStatus == CrossExperience.Constants.VOICE_STATUS.ERROR_JOIN_FEASIBILITY_CHECK_FAILED
	local voiceRetriableErrorByGameJoin = VoiceStatus.isVoiceRetriableErrorByGameJoin(voiceStatus)
		or VoiceStatus.isVoiceRetriableErrorByVoiceJoin(voiceStatus)
	local localization = useLocalization({
		errorText = "Feature.Squads.Label.VoiceErrorGeneral",
		errorButton = "Feature.Squads.Action.VoiceErrorGeneral",
	})

	local callback = React.useCallback(function()
		local function fn4(shouldIgnoreMemoryWarning: boolean?)
			dispatch(VoiceStatusChanged({
				status = CrossExperience.Constants.VOICE_STATUS.RCC_CONNECTING,
			}))
			default:join({
				partyId = partyId,
				force = true,
				shouldIgnoreMemoryWarning = shouldIgnoreMemoryWarning,
			})
		end

		if getFFlagEnableCrossExpVoiceMemoryCheck() and flag then
			local result = default:performJoinFeasibilityCheck()

			if result then
				fn4()
			else
				squadExternalContract.setSquadPrompt(store, {
					hideCancelButton = false,
					promptType = SquadPromptType.ConnectVoiceWithLowMemory,

					onConfirm = function() end,
					onCancel = function()
						fn4(true)
					end,
				})
			end
		elseif VoiceStatus.isVoiceRetriableErrorByGameJoin(voiceStatus) then
			if getFFlagEnableCrossExpVoiceMemoryCheck() then
				fn4()
			else
				dispatch(VoiceStatusChanged({
					status = CrossExperience.Constants.VOICE_STATUS.RCC_CONNECTING,
				}))
				default:join({
					partyId = partyId,
					force = true,
				})
			end
		elseif VoiceStatus.isVoiceRetriableErrorByVoiceJoin(voiceStatus) then
			default:rejoinVoice()
		end
	end, { voiceStatus, partyId, flag })

	local v = getFFlagEnableCrossExpVoiceMemoryCheck() and flag or voiceRetriableErrorByGameJoin

	if v then
		return (React.createElement(fn, {
			LayoutOrder = guiObject.LayoutOrder,
			label = localization.errorText,
			buttonLabel = localization.errorButton,
			isButtonInline = true,
			onActivated = if partyId ~= "" then callback else nil,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-banner-voice-error" or nil,
		}))
	end
	return nil
end

local function fn4(guiObject)
	local isCurrentSquadPartyVoiceEligible = useIsCurrentSquadPartyVoiceEligible()
	local isLocalPlayerPartyVoiceEligible = useIsLocalPlayerPartyVoiceEligible()
	local isAnyOtherUserPartyVoiceEligible = useIsAnyOtherUserPartyVoiceEligible()
	local localization = useLocalization({
		errorText = "Feature.Squads.Label.VoiceErrorUserIneligible",
		errorButton = "Feature.Squads.Action.VoiceErrorUserIneligible",
	})
	local appPolicy = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)

	local v = isCurrentSquadPartyVoiceEligible
		and not isLocalPlayerPartyVoiceEligible
		and isAnyOtherUserPartyVoiceEligible

	local callback = React.useCallback(function()
		if url ~= "" then
			openWebview(localization.errorButton, url)
		end
	end, { localization.errorButton })

	if not v then
		return nil
	end

	return React.createElement(fn, {
		LayoutOrder = guiObject.LayoutOrder,
		label = localization.errorText,
		buttonLabel = localization.errorButton,
		isButtonInline = false,
		onActivated = if appPolicy and url ~= "" then callback else nil,

		testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-banner-user-voice-ineligible" or nil,
	})
end

local function fn5(guiObject)
	local voiceStatus = useVoiceStatus()
	local currentSquadId = useCurrentSquadId() or ""
	local settingsAppAvailable = React.useMemo(function()
		return VoiceChat.Utils.GetSettingsAppAvailable()
	end, {})

	local appPolicy = useAppPolicy(function(p)
		return p
	end)

	local errorSubtext1 = React.useMemo(function()
		local directionsLocaleKey
		if settingsAppAvailable then
			directionsLocaleKey = appPolicy.getMicSettingsDeeplinkDirectionsLocaleKey()
		else
			directionsLocaleKey = appPolicy.getMicSettingsDirectionsLocaleKey()
		end
		return directionsLocaleKey or nil
	end, { appPolicy, settingsAppAvailable })

	local errorSubtext2 = React.useMemo(
		function(): string?
			if appPolicy.getRequiresAppRestartOnMicAccessChange() then
				return "Feature.SettingsHub.Prompt.RestartOnMicAccessChange"
			end
			return nil
		end,
		{ appPolicy, settingsAppAvailable }
	)

	local localization = useLocalization({
		errorText = "Feature.SettingsHub.Prompt.Subtitle.AllowMicrophoneAccess",
		errorSubtext1 = errorSubtext1,
		errorSubtext2 = errorSubtext2,
		errorButton = "Feature.SettingsHub.Action.OpenSettings",
	})

	local micPermissionsError = VoiceStatus.isMicPermissionsError(voiceStatus)

	local callback = React.useCallback(function()
		pcall(function()
			VoiceChat.Utils.SwitchToMicrophoneSettings()
		end)
	end, {})

	if micPermissionsError then
		return (React.createElement(fn, {
			LayoutOrder = guiObject.LayoutOrder,
			label = localization.errorText,
			sublabels = { localization.errorSubtext1, localization.errorSubtext2 },
			buttonLabel = localization.errorButton,
			isButtonInline = true,
			onActivated = if currentSquadId ~= "" and settingsAppAvailable then callback else nil,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-banner-mic-permissions" or nil,
		}))
	end
	return nil
end

local function fn6(guiObject)
	local navigation = useNavigation()
	local conversationId = useCurrentSquadParentChannelId() or ""
	local isCurrentSquadPartyVoiceEligible = useIsCurrentSquadPartyVoiceEligible()
	local isLocalPlayerPartyVoiceEligible = useIsLocalPlayerPartyVoiceEligible()

	local localization = useLocalization({
		errorText = "Feature.Squads.Label.VoiceErrorPartyNotVoiceEligible",
		errorButton = "Feature.Squads.Action.VoiceErrorPartyNotVoiceEligible",
	})

	local onActivated = React.useCallback(function()
		if conversationId ~= "" then
			pcall(function()
				navigation.navigate("CreateUnfilteredChatPartialModal", {
					conversationId = conversationId,
				})
			end)
		end
	end, { conversationId, navigation })

	if isCurrentSquadPartyVoiceEligible ~= false or not isLocalPlayerPartyVoiceEligible then
		return nil
	end

	return React.createElement(fn, {
		LayoutOrder = guiObject.LayoutOrder,
		label = localization.errorText,
		buttonLabel = localization.errorButton,
		isButtonInline = false,
		onActivated = onActivated,
		testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-banner-party-voice-ineligible" or nil,
	})
end

local function SquadLobbyBanners(p)
	local tokens = useTokens()
	local callback = React.useCallback(function(guiObject)
		if guiObject then
			p.onAbsoluteSizeChanged(guiObject.AbsoluteSize)
		end
	end, { p.onAbsoluteSizeChanged })

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		[React.Change.AbsoluteSize] = callback,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, tokens.Padding.XLarge),
			PaddingRight = UDim.new(0, tokens.Padding.XLarge),
		}),
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, tokens.Gap.Medium),
		}),
		VoiceErrorBanner = if GetFFlagEnableCrossExpVoice() then React.createElement(fn3, { LayoutOrder = 1 }) else nil,

		PartyVoiceEligibilityBanner = if GetFFlagEnableCrossExpVoice() and not defineFastFlag2
			then React.createElement(fn6, { LayoutOrder = 2 })
			else nil,

		PartyVoiceUserEligibilityBanner =
			if GetFFlagEnableCrossExpVoice() then React.createElement(fn4, { LayoutOrder = 3 }) else nil,

		VoiceMicPermissionsBanner =
			if GetFFlagEnableCrossExpVoice() then React.createElement(fn5, { LayoutOrder = 4 }) else nil,

		VoiceEuModalConnectBanner = if GetFFlagEnableCrossExpVoice() and FFlagEnableVoiceEuConsentPrompt
			then React.createElement(fn2, { LayoutOrder = 5 })
			else nil,
	})
end

return SquadLobbyBanners