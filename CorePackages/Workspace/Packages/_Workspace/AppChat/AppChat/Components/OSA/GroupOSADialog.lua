local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local DateTime = require(parent.Time).DateTime

local Constants = require(AppChat.Constants)
local Conversation = require(AppChat.Models.Conversation)
local result = require(AppChat.Logger):new(script.Name)
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local ReceivedConversation = require(AppChat.Conversations.Actions.ReceivedConversation)
local ConversationRoduxSeed = require(AppChat.Utils.ConversationRoduxSeed)

local useRecordModalSequenceResponseForConversation = require(AppChat.Hooks.useRecordModalSequenceResponseForConversation)

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize

local ButtonVariant = Foundation.Enums.ButtonVariant
local BadgeVariant = Foundation.Enums.BadgeVariant
local Orientation = Foundation.Enums.Orientation
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useDefaultFocusBehavior = ReactFocusNavigation.useDefaultFocusBehavior

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local Responsive = require(parent.Responsive)
local useLastInput = Responsive.useLastInput

local UserList = require(parent.UserList)
local UserRow = UserList.UserRow

local UserProfiles = require(parent.UserProfiles)
local useUserProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch
local getCombinedNameFromId = UserProfiles.Selectors.getCombinedNameFromId

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore
local useEffect = React.useEffect
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local AppChatNetworking = require(parent.AppChatNetworking)
local api = AppChatNetworking.rodux.GetConversationDetails.API
local api2 = AppChatNetworking.rodux.RemoveUserFromConversation.API

local useLocalization = require(parent.Localization).Hooks.useLocalization

local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local AppTelemetryLayer = require(AppChat.Telemetry.Layers.AppTelemetryLayer)

local ConversationListOverlayTelemetry = require(AppChat.Components.OSA.ConversationListOverlayTelemetry)
local ModalTelemetry = require(AppChat.Components.ModalTelemetry)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType

local shouldShowU13ChatOptInForConversation = require(AppChat.Utils.shouldShowU13ChatOptInForConversation)

local FFlagAppChatEnableU13ChatOptIn = require(parent.SharedFlags).FFlagAppChatEnableU13ChatOptIn

local FFlagFriendsChatEnableConversationConsent = require(parent.SharedFlags).FFlagFriendsChatEnableConversationConsent
local FFlagAppChatUseUserProfileHydration = require(AppChat.Flags.FFlagAppChatUseUserProfileHydration)
local useProfileName = require(AppChat.Hooks.useProfileName)
local DataStatus = require(parent.DataHydration).DataStatus
local osaViewDetailsUrl = game:DefineFastString(
	"AppChatGroupOsaViewDetailsUrl",
	"https://en.help.roblox.com/hc/en-us/articles/360000432483-Party-chat-In-App"
)

local InlineRichText = require(parent.InlineRichText)
local Renderer = InlineRichText.Renderer
local LinkBehavior = InlineRichText.Enums.LinkBehavior
local useAppPolicy = require(AppChat.Hooks.useAppPolicy)

local flag = game.PlaceId > 0

local v = {
	source = nil,
	createdAt = nil,
	title = "",
}
local ConversationListOverlay = Constants.ModalSequence.ConversationListOverlay
local OsaContextCard = Constants.OptInVariant.OsaContextCard
local Accept = Constants.ModalAction.Accept

local v2 = {
	dialogSize = DialogSize.Medium,
	disablePortal = false,
	hasBackdrop = true,
	onClose = function() end,
	onJoin = function() end,
	onDecline = function() end,
}

local function resolveModalVariant(modalVariant, p) -- 1 equivalent call inferred from this helper
	if modalVariant then
		return modalVariant
	end
	if shouldShowU13ChatOptInForConversation(p) then
		return Constants.OptInVariant.ChatOptInInfoCard
	end
	return OsaContextCard
end

local function GroupOSADialog(p)
	local union = Cryo.Dictionary.union(v2, p)

	local modalVariant = if FFlagAppChatEnableU13ChatOptIn then union.modalVariant else OsaContextCard

	local dispatch = useDispatch()
	local store = useStore()
	local localUserId = useLocalUserId()
	local tokens = useTokens()

	local appPolicy = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)
	local linkerOptions = React.useMemo(function()
		return {
			evaluateLinkBehavior = function(_, _)
				if appPolicy and not flag then
					return LinkBehavior.Webview
				end
				return LinkBehavior.Hide
			end,
		}
	end, { appPolicy })

	local isDisabled, setIsDisabled = React.useState(false)
	useEffect(function()
		return function()
			setIsDisabled(false)
		end
	end, {})

	local telemetry = useTelemetry(AppTelemetryLayer.Context)
	useEffect(function()
		telemetry.emit(ConversationListOverlayTelemetry.Events.ModalRendered, {
			modalVariant = modalVariant,
			conversationId = union.conversationId,
			impressionId = union.impressionId,
		})
	end, { telemetry, union.impressionId, union.conversationId, modalVariant })
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local getConversationFromId = useGetConversationFromId(union.conversationId)
	local v3 = getConversationFromId or v

	if FFlagAppChatEnableU13ChatOptIn then
		modalVariant = resolveModalVariant(modalVariant, v3) -- inferred equivalent call
	end
	useEffect(function()
		if not union.conversationId or getConversationFromId then
			return
		end
		if not FFlagFriendsChatEnableConversationConsent then
			dispatch(api(union.conversationId)):catch(function(err)
				result:warning("Error fetching conversation in GroupOSADialog: " .. tostring(err))
				union.onClose()
			end)
			return
		end

		local conversation = GetConversationStore(false).getConversation(union.conversationId, false)
		if conversation then
			dispatch(
				ReceivedConversation(ConversationRoduxSeed.normalizeStoreConversationForRodux(conversation))
			)
		end

		if not ConversationRoduxSeed.isFriendsPlaceholderConversationId(union.conversationId) then
			dispatch(api(union.conversationId)):catch(function(err)
				result:warning("Error fetching conversation in GroupOSADialog: " .. tostring(err))
				if conversation == nil then
					union.onClose()
				end
			end)
		end
	end, { dispatch, union.conversationId, getConversationFromId, union.onClose })

	local source = v3.source

	local result2 = useSelector(function(p)
		return getDeepValue2(p, `ChatAppReducer.ParticipantMetadata.{union.conversationId or ""}`)
	end)

	useEffect(function()
		if source ~= "channels" or union.conversationId == nil then
			return
		end
		dispatch(AppChatNetworking.rodux.GetConversationsParticipantsMetadata.API({ union.conversationId })):catch(function()
			result:warning("Error in GroupOSADialog -> GetConversationsParticipantsMetadata")
		end)
	end, { dispatch, union.conversationId, source })

	local result3 = React.useMemo(function()
		if not result2 then
			return nil
		end
		for k, v in result2 do
			if v.isInviter then
				return k
			end
		end
		return nil
	end, { result2 })

	local userProfilesFetch, profileName
	if FFlagAppChatUseUserProfileHydration then
		profileName = useProfileName(result3)
	else
		userProfilesFetch = useUserProfilesFetch({
			userIds = if result3 then { result3 } else {},
			query = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds,
		})
	end

	local result4 = React.useMemo(function()
		if not v3 or not v3.participants then
			return {}
		end
		return Cryo.List.filter(v3.participants, function(participant)
			return tostring(participant) ~= localUserId
		end)
	end, { v3, localUserId })

	local creation_date = React.useMemo(function()
		if v3.createdAt then
			return DateTime.fromIsoDate(v3.createdAt):Format("MMM DD, YYYY")
		end
		result:warning("Conversation createdAt not found for conversationId: " .. tostring(union.conversationId))
		return " - "
	end, { v3, union.conversationId })

	local data = if userProfilesFetch then userProfilesFetch.data else nil
	local combinedName = if FFlagAppChatUseUserProfileHydration then profileName.combinedName else nil

	local v4
	if FFlagAppChatUseUserProfileHydration then
		v4 = profileName.status == DataStatus.NotReady and combinedName == nil
	elseif userProfilesFetch then
		v4 = userProfilesFetch.loading
	else
		v4 = false
	end

	local combinedName2 = React.useMemo(function()
		if FFlagAppChatUseUserProfileHydration then
			return combinedName
		end
		if not result3 or not data then
			return nil
		end
		return getCombinedNameFromId(data, result3)
	end, { result3, data, combinedName })

	local flag2 = v3.conversationType == Conversation.Type.MULTI_USER_CONVERSATION

	local localization = useLocalization({
		titleText = "Feature.Chat.Heading.YouWereInvitedToGroup",
		inviterTitleText = {
			"Feature.Chat.Heading.UserInvitedYouToJoinAGroup",
			combinedName = combinedName2 or "",
		},
		inviterTitleTextOneToOne = {
			"Feature.Chat.Heading.UserInvitedYouToJoin",
			combinedName = combinedName2 or "",
		},
		subtitleText = {
			"Feature.Chat.Description.ConversationInviteGroupCreatedOn",
			creation_date = creation_date,
		},
		footerText = {
			"Feature.Chat.Description.OSAGroupDescriptionWithLinker",
			osaViewDetailsUrl = osaViewDetailsUrl,
		},
		joinButtonText = "Feature.Chat.Action.GroupOSAJoin",
		declineButtonText = "Feature.Chat.Action.GroupOSADoNotJoin",
		blockedText = "Feature.Chat.Label.Blocked",
	})

	local children = React.useMemo(
		function()
			local children = {}

			for layoutOrder, v in result4 do
				local entityId = tostring(v)

				local v5 = result2 and result2[entityId]

				if not v5 then
					result:debug("Metadata not found for participant: " .. entityId)
				end

				local isBlocked = v5 and v5.isBlocked

				local row = React.createElement(UserRow, {
					entityId = entityId,
					layoutMode = "wide",
					onActivated = if union.onViewUserProfile ~= nil
						then function()
							union.onClose()
							union.onViewUserProfile(entityId, {})
						end
						else nil,
				})

				children["Participant_" .. entityId] = React.createElement(Foundation.View, {
					tag = "size-full-0 auto-y",
					LayoutOrder = layoutOrder,
				}, {
					Row = row,
					Badge = isBlocked and React.createElement(
						Foundation.View,
						{ tag = "position-center-right anchor-center-right auto-xy", ZIndex = 2 },
						{
							BadgeContent = React.createElement(Foundation.Badge, {
								text = localization.blockedText,
								variant = BadgeVariant.Warning,
							}),
						}
					) or nil,
				})
			end
			return children
		end,
		{
			result4,
			result2,
			localization.blockedText,
			union.onViewUserProfile,
			union.onClose,
		}
	)

	local callback = React.useCallback(function()
		telemetry.emit(ConversationListOverlayTelemetry.Events.ModalAction, {
			modalVariant = modalVariant,
			action = ModalTelemetry.Enums.ModalActions.Dismiss,
			conversationId = union.conversationId,
			impressionId = union.impressionId,
		})
		union.onClose()
	end, { union.onClose, telemetry, union.impressionId, union.conversationId, modalVariant })

	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					callback()
					object:cancel()
				end),
			},
		}
	end, { callback })

	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		shouldRestoreFocus = false,
		eventHandlers = eventHandlers,
		eventMap = eventMap,
	})

	local ref, ref2 = useDefaultFocusBehavior(focusRoot)

	local lastInput = useLastInput()
	local isDirectional = lastInput == Responsive.Input.Directional

	local callback2 = React.useCallback(function()
		squadExternalContract.setSquadPrompt(store, {
			hideCancelButton = true,
			promptType = SquadPromptType.Error,
		})
	end, { squadExternalContract.setSquadPrompt, store })

	local recordModalSequenceResponseForConversation = useRecordModalSequenceResponseForConversation(union.conversationId)
	local onActivated = React.useCallback(
		function()
			if isDisabled then
				return
			end
			setIsDisabled(true)

			local v = {
				modalVariant = modalVariant,
				action = ModalTelemetry.Enums.ModalActions.PrimaryCta,
				conversationId = union.conversationId,
				impressionId = union.impressionId,
			}
			telemetry.emit(ConversationListOverlayTelemetry.Events.ModalAction, v)
			recordModalSequenceResponseForConversation(Accept, ConversationListOverlay, nil, modalVariant)
				:andThen(function()
					telemetry.emit(
						ConversationListOverlayTelemetry.Events.ModalActionResult,
						Cryo.Dictionary.union(v, {
							actionResult = ModalTelemetry.Enums.ModalActionResults.Success,
						})
					)
					union.onJoin()
				end)
				:catch(function(err)
					telemetry.emit(
						ConversationListOverlayTelemetry.Events.ModalActionResult,
						Cryo.Dictionary.union(v, {
							actionResult = ModalTelemetry.Enums.ModalActionResults.Failure,
						})
					)
					result:warning(`Error in GroupOSADialog Join-> RecordModalSequenceResponse: {tostring(err)}`)
					callback2()
					union.onClose()
				end)
		end,
		{
			union.onJoin,
			union.onClose,
			callback2,
			recordModalSequenceResponseForConversation,
			dispatch,
			union.conversationId,
			modalVariant,
			telemetry,
			union.impressionId,
			isDisabled,
		}
	)
	local onActivated2 = React.useCallback(
		function()
			if isDisabled then
				return
			end
			setIsDisabled(true)

			local v = {
				modalVariant = modalVariant,
				action = ModalTelemetry.Enums.ModalActions.SecondaryCta,
				conversationId = union.conversationId,
				impressionId = union.impressionId,
			}
			telemetry.emit(ConversationListOverlayTelemetry.Events.ModalAction, v)
			if union.conversationId then
				if v3.conversationType == Conversation.Type.MULTI_USER_CONVERSATION then
					dispatch(api2(union.conversationId, localUserId))
						:andThen(function()
							telemetry.emit(
								ConversationListOverlayTelemetry.Events.ModalActionResult,
								Cryo.Dictionary.union(v, {
									actionResult = ModalTelemetry.Enums.ModalActionResults.Success,
								})
							)
							union.onDecline()
						end)
						:catch(function(err)
							telemetry.emit(
								ConversationListOverlayTelemetry.Events.ModalActionResult,
								Cryo.Dictionary.union(v, {
									actionResult = ModalTelemetry.Enums.ModalActionResults.Failure,
								})
							)
							result:warning(
								`Error in GroupOSADialog Decline -> RemoveUserFromConversation: {tostring(err)}`
							)
							callback2()
							union.onClose()
						end)
				else
					telemetry.emit(
						ConversationListOverlayTelemetry.Events.ModalActionResult,
						Cryo.Dictionary.union(v, {
							actionResult = ModalTelemetry.Enums.ModalActionResults.Success,
						})
					)
					union.onDecline()
				end
			end
		end,
		{
			union.onDecline,
			union.onClose,
			callback2,
			dispatch,
			union.conversationId,
			modalVariant,
			v3,
			localUserId,
			telemetry,
			union.impressionId,
			isDisabled,
			localUserId,
		}
	)

	local flag3 = v3.source == "channels" and result2 == nil
	local v5 = result3 ~= nil and v4
	local v6 = not getConversationFromId or flag3 or v5

	local text
	if combinedName2 then
		text = if flag2 then localization.inviterTitleText else localization.inviterTitleTextOneToOne
	else
		text = localization.titleText
	end

	local element = React.useMemo(function()
		return React.createElement(
			Foundation.View,
			{ tag = "col gap-medium size-full-0 auto-y margin-top-small" },
			{
				Heading = React.createElement(Skeleton, {
					Size = UDim2.new(0.6, 0, 0, tokens.Size.Size_1100),
					radius = Radius.Medium,
					LayoutOrder = 1,
				}),
				Row1 = React.createElement(Skeleton, {
					Size = UDim2.new(1, 0, 0, tokens.Size.Size_1200),
					radius = Radius.Medium,
					LayoutOrder = 2,
				}),
				Row2 = React.createElement(Skeleton, {
					Size = UDim2.new(1, 0, 0, tokens.Size.Size_1200),
					radius = Radius.Medium,
					LayoutOrder = 3,
				}),
				Row3 = React.createElement(Skeleton, {
					Size = UDim2.new(1, 0, 0, tokens.Size.Size_1200),
					radius = Radius.Medium,
					LayoutOrder = 4,
				}),
				Footer = React.createElement(Skeleton, {
					Size = UDim2.new(1, 0, 0, tokens.Size.Size_800),
					radius = Radius.Medium,
					LayoutOrder = 5,
				}),
			}
		)
	end, { tokens })

	local element2 = React.useMemo(
		function()
			return React.createElement(
				Foundation.View,
				{ tag = "col gap-medium size-full-0 auto-y" },
				{
					DialogContentHeader = React.createElement(Dialog.Text, {
						Text = localization.subtitleText,
						LayoutOrder = 1,
					}),
					GroupMemberList = React.createElement(
						Foundation.View,
						{ tag = "col size-full-0 auto-y", LayoutOrder = 2 },
						children
					),
					DialogContentFooter = React.createElement(Renderer, {
						text = localization.footerText,
						textStyle = tokens.Color.Content.Default,
						fontStyle = tokens.Typography.BodyMedium,
						linkerOptions = linkerOptions,
						wrapperProps = { tag = "size-full-0 auto-y", LayoutOrder = 3 },
					}),
				}
			)
		end,
		{
			localization.subtitleText,
			localization.footerText,
			children,
			tokens.Color.Content.Default,
			tokens.Typography.BodyMedium,
			linkerOptions,
		}
	)

	return React.createElement(Dialog.Root, {
		ref = ref2,
		size = union.dialogSize,

		onClose = if isDirectional then nil else callback,
		hasBackdrop = union.hasBackdrop,
		disablePortal = union.disablePortal,
	}, {
		DialogTitle = not v6 and React.createElement(Dialog.Title, {
			text = text,
			LayoutOrder = 1,
		}),

		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			if v6 then element else element2
		),

		DialogActions = not v6 and React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			orientation = Orientation.Vertical,
			actions = {
				{
					text = localization.joinButtonText,
					variant = ButtonVariant.Emphasis,
					ref = ref,
					onActivated = onActivated,
					isDisabled = isDisabled,
				},
				{
					text = localization.declineButtonText,
					variant = ButtonVariant.Standard,
					onActivated = onActivated2,
					isDisabled = isDisabled,
				},
			},
		}),
	})
end
return GroupOSADialog