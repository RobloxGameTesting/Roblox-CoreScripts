local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local RoactNavigation = require(parent.RoactNavigation)
local UIBlox = require(parent.UIBlox)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useVoiceStatus = require(parent.CrossExperienceVoice).Hooks.useVoiceStatus

local Constants = require(Squads.Common.Constants)
local dependencies = require(Squads.dependencies)
local Logger = require(Squads.Logger)
local ModelTypes = require(Squads.Common.ModelTypes)
local SquadLobbyActionBar = require(script.Parent.SquadLobbyActionBar)
local SquadLobbyUserGrid = require(script.Parent.SquadLobbyUserGrid)
local SquadLobbyRegroupRow = require(script.Parent.SquadLobbyRegroupRow)
local SquadLobbyLuckyRecommendationRow = require(script.Parent.SquadLobbyLuckyRecommendationRow)
local SquadLobbyVoiceChatMenu = require(script.Parent.SquadLobbyVoiceChatMenu)
local SquadLobbyBanners = require(script.Parent.SquadLobbyBanners)
local SquadLobbyUserDropdownMenu = require(script.Parent.SquadLobbyUserDropdownMenu)
local SquadLobbyJoinDialogContainer = require(script.Parent.SquadLobbyJoinDialog.SquadLobbyJoinDialogContainer)
local SquadPartySheetActionEnum = require(Squads.Enums.SquadPartySheetActionEnum)
local SquadUserPartyStatus = require(Squads.Enums.SquadUserPartyStatus)

local Cryo = dependencies.Cryo
local Foundation = dependencies.Foundation
local LuauPolyfill = dependencies.LuauPolyfill
local NetworkingSquads = dependencies.NetworkingSquads
local React = dependencies.React
local Roact = dependencies.Roact
local SharedFlags = dependencies.SharedFlags
local Enums = require(parent.SquadsCore.Enums)
local EventNames = require(parent.SquadsCore.EventNames)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local SquadPromptType = Enums.SquadPromptType
local SquadCoplayJoin = Enums.SquadCoplayJoin
local SquadViewFlags = require(parent.SquadsCore.SquadExternalContractProvider).SquadViewFlags
local SquadLobbySessionProvider = require(parent.SquadsCore.SquadSessionProvider).SquadLobbySessionProvider
local logInExpCoplayTelemetry = require(parent.SquadsCore.logInExpCoplayTelemetry)
local createOrJoinSquad = require(parent.SquadsCore.Thunks).createOrJoinSquad
local UserBlockingNetworking = dependencies.UserBlockingNetworking
local useCurrentSquadSelector = dependencies.Hooks.useCurrentSquadSelector
local useDispatch = dependencies.Hooks.useDispatch
local useEffectOnce = dependencies.Hooks.useEffectOnce
local useNavigation = dependencies.useNavigation
local usePrevious = dependencies.Hooks.usePrevious
local useSelector = dependencies.Hooks.useSelector
local useStore = dependencies.Hooks.useStore
local useSquadState = require(parent.SquadsCore.Hooks).useSquadState
local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)
local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local useSignalState = require(parent.SignalsReact).useSignalState
local presenceStore = DataHydration.Presence.PresenceStore.get()
local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType

local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useStyle = UIBlox.Core.Style.useStyle
local useTokens = Foundation.Hooks.useTokens

local clearInterval = LuauPolyfill.clearInterval
local setInterval = LuauPolyfill.setInterval

local defineFastFlag = game:DefineFastFlag("EnableSquadLobbyBanners", false)
local FFlagEnableSquadTopBannerWideMode = SharedFlags.FFlagEnableSquadTopBannerWideMode
local FFlagMakeCreateOrJoinSquadAThunks = SharedFlags.FFlagMakeCreateOrJoinSquadAThunks
local defineFastInt = game:DefineFastInt("PartyInviteeNoResponseDurationSeconds", 3)
local defineFastInt2 = game:DefineFastInt("PartyUserInvitedDurationSeconds", 10)
local squadQuickStartExperimentation = dependencies.SocialExperiments.SquadQuickStartExperimentation

local squadCoordinationExperienceJoinExperimentation = dependencies.SocialExperiments.SquadCoordinationExperienceJoinExperimentation
local squadRegroupExperimentation = dependencies.SocialExperiments.SquadRegroupExperimentation
local luckyRecommendationExperimentation = dependencies.SocialExperiments.LuckyRecommendationExperimentation
local FFlagEnablePartyQuickStartButton = SharedFlags.FFlagEnablePartyQuickStartButton
local FFlagEnablePartyVoiceChangersInLua = SharedFlags.FFlagEnablePartyVoiceChangersInLua
local FFlagEnableSquadRegroupExperimentation = SharedFlags.FFlagEnableSquadRegroupExperimentation

local FFlagEnableSquadRegroupExperimentationSmallScreenFix = SharedFlags.FFlagEnableSquadRegroupExperimentationSmallScreenFix
local FFlagEnableSquadRegroupServerCapacityCheck = SharedFlags.FFlagEnableSquadRegroupServerCapacityCheck
local FFlagAppChatShowOSAOnPageEntry = SharedFlags.FFlagAppChatShowOSAOnPageEntry
local FFlagSquadMemberJoinDialogAndOverflowMenu = require(Squads.Flags.FFlagSquadMemberJoinDialogAndOverflowMenu)

local function SquadLobby(props)
	local tokens = useTokens()
	local dispatch = useDispatch()
	local localUserId = tonumber(useLocalUserId()) or 0
	local style = useStyle()
	local squadState = useSquadState()
	local navigation = useNavigation()
	local isWideMode = props.isWideMode
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local state, setState = React.useState(0)

	local voiceStatus = useVoiceStatus()

	if FFlagEnableSquadTopBannerWideMode then
		local ref = React.useRef(HttpService:GenerateGUID())
		React.useEffect(function()
			if not isWideMode then
				local current = ref.current
				squadExternalContract.disableSquadTopBanner(current, true)

				local listener = navigation and navigation.addListener(RoactNavigation.Events.WillBlur, function(p)
					if p.state.routeName ~= "SquadInviteFriends" and p.state.routeName ~= "SquadLobby" then
						squadExternalContract.disableSquadTopBanner(current, false)
					else
						squadExternalContract.disableSquadTopBanner(current, true)
					end
				end)

				return function()
					if listener then
						listener.remove()
						listener = nil
					end

					squadExternalContract.disableSquadTopBanner(current, false)
				end
			end

			return function() end
		end, { squadExternalContract.disableSquadTopBanner, navigation, isWideMode })

		React.useEffect(function()
			squadExternalContract.updateSquadViewFlags(SquadViewFlags.SquadLobby, true)
			return function()
				squadExternalContract.updateSquadViewFlags(SquadViewFlags.SquadLobby, false)
			end
		end, { squadExternalContract.updateSquadViewFlags })
	else
		React.useEffect(function()
			squadExternalContract.updateSquadViewFlags(SquadViewFlags.SquadLobby, true)

			local listener = navigation and navigation.addListener(RoactNavigation.Events.WillBlur, function(p)
				if p.state.routeName ~= "SquadInviteFriends" and p.state.routeName ~= "SquadLobby" then
					squadExternalContract.updateSquadViewFlags(SquadViewFlags.SquadLobby, false)
				else
					squadExternalContract.updateSquadViewFlags(SquadViewFlags.SquadLobby, true)
				end
			end)
			return function()
				if listener then
					listener.remove()
					listener = nil
				end
				squadExternalContract.updateSquadViewFlags(SquadViewFlags.SquadLobby, false)
			end
		end, { squadExternalContract.updateSquadViewFlags, navigation })
	end

	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(Vector2.zero)
	local callback = React.useCallback(function(guiObject)
		setState3(guiObject.AbsoluteSize)
	end, { setState3 })

	local currentSquadSelector = useCurrentSquadSelector()
	local squadId = if currentSquadSelector then currentSquadSelector.squadId else ""
	local members = currentSquadSelector and currentSquadSelector.members

	local callback2 = React.useCallback(function(p)
		if p.Squad and p.Squad.Squad and p.Squad.Squad.currentSquad then
			return p.Squad.Squad.currentSquad.parentChannelId or ""
		end

		return ""
	end, {})
	local result = useSelector(callback2)

	local store = useStore()
	local param = navigation.getParam("conversationId") or ""
	local getConversationFromId = squadExternalContract.useGetConversationFromId(param)
	local participants = getConversationFromId and getConversationFromId.participants
	local invitees = currentSquadSelector and currentSquadSelector.invitees

	local squadCreateOrJoinAttemptId

	local param2 = navigation.getParam("extraParams") or {}
	local paramSquadId = param2.squadId
	if squadQuickStartExperimentation.getPartyQuickStartChangesEnabled() and FFlagEnablePartyQuickStartButton then
		squadCreateOrJoinAttemptId = param2.squadCreateOrJoinAttemptId
	end
	local scheduledGroupUpId = param2.scheduledGroupUpId

	local callback3 = React.useCallback(function()
		squadExternalContract.setSquadPrompt(store, {
			hideCancelButton = true,
			promptType = SquadPromptType.Error,
			onConfirm = function()
				props.navigateAwayFromSquad()
			end,
		})
	end, { props.navigateAwayFromSquad, store, squadExternalContract.setSquadPrompt })

	local callback4 = React.useCallback(function(parentChannelId: string)
		if FFlagMakeCreateOrJoinSquadAThunks then
			dispatch(
				createOrJoinSquad(
					parentChannelId,
					squadExternalContract.setSquadPrompt,
					squadExternalContract.fireSquadAnalytics,
					squadExternalContract.squadLocation,
					squadCreateOrJoinAttemptId,
					props.navigateAwayFromSquad,
					scheduledGroupUpId
				)
			)
		else
			local result = dispatch(NetworkingSquads.CreateOrJoinSquad.API({
				parentChannelId = parentChannelId,
				leaveExisting = true,
				squadLocation = squadExternalContract.squadLocation,
				partyAttemptId = squadCreateOrJoinAttemptId,
			}))
			result = result:andThen(function(p)
				local groupUpId = p.responseBody.groupUp.groupUpId
				local members = p.responseBody.groupUp.members

				if groupUpId and members then
					logInExpCoplayTelemetry(
						groupUpId,
						members,
						squadExternalContract.squadLocation,
						SquadCoplayJoin.PartyJoin,
						squadExternalContract.fireSquadAnalytics
					)
				end
			end)

			result:catch(function(_)
				callback3()
			end)
		end
	end, {
		dispatch,
		if FFlagMakeCreateOrJoinSquadAThunks then createOrJoinSquad else nil,
		if FFlagMakeCreateOrJoinSquadAThunks then props.navigateAwayFromSquad else nil,
		if not FFlagMakeCreateOrJoinSquadAThunks then callback3 else nil,
		if FFlagMakeCreateOrJoinSquadAThunks then squadExternalContract.setSquadPrompt else nil,
		squadExternalContract.squadLocation,
		squadExternalContract.fireSquadAnalytics,
		squadCreateOrJoinAttemptId,
		scheduledGroupUpId,
	})

	local v = paramSquadId and paramSquadId ~= squadId

	React.useEffect(function()
		if v then
			squadExternalContract.setSquadPrompt(store, {
				promptType = SquadPromptType.JoinAnotherSquad,
				onConfirm = function()
					callback4(param)
				end,
				onCancel = function()
					props.navigateAwayFromSquad()
				end,
			})

			navigation.setParams({ squadId = nil })
		end
	end, {
		paramSquadId,
		squadExternalContract.setSquadPrompt,
		callback4,
		param,
		props.navigateAwayFromSquad,
		v,
	})

	useEffectOnce(function()
		if v then
			return
		end

		if
			FFlagAppChatShowOSAOnPageEntry
			and squadExternalContract.shouldShowOSAForConversation
			and squadExternalContract.shouldShowOSAForConversation(getConversationFromId)
		then
			props.navigateAwayFromSquad()
			return
		end

		if squadId == "" then
			if getConversationFromId and getConversationFromId.source == "friends" then
				Logger:debug(
					"Channel does not exist for: {}. Creating a friend conversation.",
					param
				)
				dispatch(squadExternalContract.createFriendConversation(param))
					:andThen(function(p)
						if p and p.id then
							callback4(p.id)
						end
					end)
					:catch(function(err)
						Logger:debug("Error while trying to create a friend conversation: {}", err)
						callback3()
					end)
			else
				callback4(param)
			end
		end
	end, {
		dispatch,
		squadExternalContract.createFriendConversation,
		param,
		getConversationFromId,
		callback4,
		callback3,
	})

	local users, setUsers = React.useState({})

	local userIdSet = React.useMemo(function()
		local userIdSet = {}
		if members then
			for _, member in ipairs(members) do
				userIdSet[tostring(member.userId)] = true
			end
		end

		return userIdSet
	end, { members })

	local callback5 = React.useCallback(function(userIds, byUserId, dict)
		local users = {}
		local numberOfUpdatesPending = 0

		if byUserId and #Cryo.Dictionary.keys(byUserId) == 0 then
			table.insert(users, { userId = localUserId, partyStatus = SquadUserPartyStatus.Connecting })
		elseif userIds then
			local now = os.time()

			for _, userId in ipairs(userIds) do
				local partyStatus = SquadUserPartyStatus.Inactive

				if byUserId[userId] then
					partyStatus = SquadUserPartyStatus.Active
				else
					local key = dict and Cryo.List.findWhere(dict, function(p)
						return userId == tostring(p.userId)
					end)

					if key then
						local v = math.floor(dict[key].invitedAtTimestampMs / 1000) or 0

						if v > now then
							continue
						end

						if now - v < defineFastInt2 then
							partyStatus = SquadUserPartyStatus.Invited
							numberOfUpdatesPending += 1
						elseif now - v < defineFastInt + defineFastInt2 then
							partyStatus = SquadUserPartyStatus.NoResponse
							numberOfUpdatesPending += 1
						end
					end
				end

				table.insert(users, {
					userId = tonumber(userId),
					partyStatus = partyStatus,
				})
			end
		end

		return { users = users, numberOfUpdatesPending = numberOfUpdatesPending }
	end, {})

	React.useEffect(function()
		local result = callback5(participants, userIdSet, invitees)
		setUsers(result.users)

		local result2
		result2 = setInterval(function()
			local result = callback5(participants, userIdSet, invitees)
			setUsers(result.users)

			if result.numberOfUpdatesPending == 0 then
				clearInterval(result2)
			end
		end, 1000)

		return function()
			clearInterval(result2)
		end
	end, { userIdSet, invitees, participants, callback5 })

	local previous = usePrevious(squadId) or ""
	React.useEffect(
		function()
			if previous ~= "" and squadId == "" then
				props.navigateAwayFromSquad()
			elseif squadId ~= "" and param ~= "" and result ~= "" and result ~= param then
				local actions = {
					RoactNavigation.Actions.navigate({
						routeName = "ChatConversation",
						params = { conversationId = result },
					}),
					RoactNavigation.Actions.navigate({
						routeName = "SquadLobby",
						params = { conversationId = result },
					}),
				}

				if isWideMode then
					navigation.navigate(
						"ChatLanding",
						{ conversationId = result },
						RoactNavigation.StackActions.reset({
							index = 2,
							actions = actions,
						})
					)
				else
					table.insert(
						actions,
						1,
						RoactNavigation.Actions.navigate({ routeName = "ChatLanding" })
					)

					navigation.navigate(
						"ChatLandingStack",
						{ conversationId = result },
						RoactNavigation.StackActions.reset({
							index = 3,
							actions = actions,
						})
					)
				end
			end
		end,
		{
			navigation,
			result,
			param,
			squadId,
			props.navigateAwayFromSquad,
		}
	)

	local previous2 = usePrevious(members)
	React.useEffect(function()
		local userIds = {}
		if members then
			for _, member in pairs(members) do
				local found = false
				if previous2 then
					for _, v in pairs(previous2) do
						if v.userId == member.userId then
							found = true
							break
						end
					end
				end

				if not found then
					table.insert(userIds, member.userId)
					if localUserId ~= member.userId then
						dispatch(UserBlockingNetworking.IsBlockedById.API({
							userId = member.userId,
							currentUserId = localUserId,
						}))
					end
				end
			end
		end
	end, { members, localUserId, previous2 })

	local toggleVoiceChatMenu = React.useCallback(function()
		setState2(not state2)
	end, { state2, setState2 })

	local y = Constants.SQUAD_LOBBY_ACTION_BAR_HEIGHT + 26 + 20

	local yOffset = Constants.SQUAD_LOBBY_ACTION_BAR_HEIGHT + 20
	local userId, setUserId = React.useState(nil)
	local state4, setState4 = React.useState(false)

	local onAbsoluteSizeChanged = React.useCallback(function(vector2: Vector2)
		if vector2.Y > 0 then
			setState(vector2.Y + tokens.Gap.Medium)
		else
			setState(0)
		end
	end, { setState, tokens })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local result = {}
			for _, member in ipairs(members or {}) do
				local userId = tostring(member.userId)
				result[userId] = presenceStore.GetPresenceByUserId(userId).data(p)
			end
			return result
		end)
	end, { members })

	local signalState = useSignalState(computed)

	local flag = not FFlagEnableSquadRegroupServerCapacityCheck or Players.MaxPlayers > 1

	local result2 = React.useMemo(function(): boolean
		if
			not (
				squadRegroupExperimentation.getSquadRegroupEnabled()
				and props.isInExperience
				and flag
				and currentSquadSelector
				and currentSquadSelector.members
				and #currentSquadSelector.members > 1
				and currentSquadSelector.selfPermissions
				and currentSquadSelector.selfPermissions.canSeeRegroupJoinButton
			)
		then
			return false
		end

		local entry = signalState[tostring(localUserId)]
		if entry == nil then
			return false
		end

		for k, state in pairs(signalState) do
			if
				state ~= nil
				and k ~= tostring(localUserId)
				and (
					state.userPresenceType == PresenceType.Online
					or state.userPresenceType == PresenceType.InGame
						and entry.gameId ~= ""
						and state.gameId ~= ""
						and entry.gameId ~= state.gameId
				)
			then
				return true
			end
		end

		return false
	end, {
		signalState,
		localUserId,
		props.isInExperience,
		currentSquadSelector,
		flag,
	})

	local v2 = false
	if luckyRecommendationExperimentation.getLuckyRecommendationEnabled() then
		local flag2 = members ~= nil and #members >= 2
		v2 = not props.isInExperience and flag2
	end

	local yOffset2 = tokens.Size.Size_1000 + tokens.Padding.Medium * 2
	local v3 = FFlagEnableSquadRegroupExperimentationSmallScreenFix and result2

	local v4 = if result2 and not v3 or v2 then tokens.Gap.XXLarge + yOffset2 else 0

	local squadLobbyBanners = React.useMemo(function()
		if defineFastFlag then
			return (React.createElement(SquadLobbyBanners, {
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			}))
		end
		return nil
	end, { onAbsoluteSizeChanged })

	local navigateToSquadInviteFriends = React.useCallback(function()
		props.navigateToSquadInviteFriends(result)
	end, { result, props.navigateToSquadInviteFriends })

	local squadLobbyUsersScrollingFrame = React.useMemo(function()
		return React.createElement("ScrollingFrame", {
			Position = UDim2.fromOffset(0, state),
			Size = UDim2.new(1, 0, 1, -(state + v4)),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarImageColor3 = style.Theme.UIEmphasis.Color,
			ScrollBarImageTransparency = style.Theme.UIEmphasis.Transparency,
			ScrollBarThickness = 4,
			Selectable = false,
			ZIndex = 0,
			[React.Change.AbsoluteSize] = callback,
		}, {
			FrameContents = if v3
				then React.createElement(
					Foundation.View,
					{ tag = "auto-y size-full-0 bg-surface-0 col align-x-center align-y-top" },
					{
						UserGridContainer = React.createElement(
							Foundation.View,
							{ tag = "auto-y size-full-0 bg-surface-0", LayoutOrder = 1 },
							{
								SquadLobbyUserGrid = React.createElement(SquadLobbyUserGrid, {
									containerSize = state3 - Vector2.new(0, y + tokens.Gap.Medium + yOffset2),
									paddingBottom = UDim.new(0, 0),
									users = users,
									isInExperience = props.isInExperience,
									onUserCardActivated = function(p: string)
										squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
											parentChannelId = result,
											actionType = SquadPartySheetActionEnum.UserCardClicked,
											voiceStatus = voiceStatus,
										})
										setUserId(p)
										setState4(true)
									end,
									navigateToHomePage = props.navigateToHomePage,
									navigateToSquadInviteFriends = navigateToSquadInviteFriends,
									openSquadVoiceAbuseReport = props.openSquadVoiceAbuseReport,
								}),
							}
						),

						RegroupRowSpacer = React.createElement(Foundation.View, {
							tag = "bg-surface-0",
							Size = UDim2.new(1, 0, 0, tokens.Gap.Medium),
							LayoutOrder = 2,
						}),
						SquadLobbyRegroupRow = React.createElement(Foundation.View, {
							tag = "bg-surface-0",
							Size = UDim2.new(1, 0, 0, yOffset2),
							LayoutOrder = 3,
						}, {
							Row = React.createElement(SquadLobbyRegroupRow, {
								localUserId = localUserId,
							}),
						}),
						BottomPadding = React.createElement(Foundation.View, {
							tag = "bg-surface-0",
							Size = UDim2.new(1, 0, 0, y),
							LayoutOrder = 4,
						}),
					}
				)
				else nil,

			SquadLobbyUserGrid = if v3
				then nil
				else React.createElement(SquadLobbyUserGrid, {
					containerSize = state3 - Vector2.new(0, y),
					paddingBottom = UDim.new(0, y),
					users = users,
					isInExperience = props.isInExperience,
					onUserCardActivated = function(p: string)
						squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
							parentChannelId = result,
							actionType = SquadPartySheetActionEnum.UserCardClicked,
							voiceStatus = voiceStatus,
						})
						setUserId(p)
						setState4(true)
					end,
					navigateToHomePage = props.navigateToHomePage,
					navigateToSquadInviteFriends = navigateToSquadInviteFriends,
					openSquadVoiceAbuseReport = props.openSquadVoiceAbuseReport,
				}),
		})
	end, {
		setUserId,
		setState4,
		state3,
		members,
		navigateToSquadInviteFriends,
		callback,
		props.navigateToHomePage,
		y,
		state,
		if result2 or v2 then v4 else nil,
		users,
		v3,
		if v3 then yOffset2 else nil,
		if v3 then localUserId else nil,
		voiceStatus,
		props.openSquadVoiceAbuseReport,
	})

	local squadLobbyActionBar = React.useMemo(function()
		return React.createElement(SquadLobbyActionBar, {
			squadState = squadState,
			anchorPoint = Vector2.new(0.5, 1),
			hasUnreadMessages = if getConversationFromId and getConversationFromId.hasUnreadMessages
				then getConversationFromId.hasUnreadMessages
				else false,

			navigateAwayFromSquad = props.navigateAwayFromSquad,
			navigateToChat = props.navigateToChat,
			navigateToHomePage = props.navigateToHomePage,
			toggleVoiceChatMenu = toggleVoiceChatMenu,
			position = UDim2.new(0.5, 0, 1, -20),
			squadId = squadId,
			isInExperience = props.isInExperience,
		})
	end, {
		squadId,
		props.isInExperience,
		props.navigateToChat,
		props.navigateToHomePage,
		squadState,
		toggleVoiceChatMenu,
		getConversationFromId and getConversationFromId.hasUnreadMessages,
	})

	local squadLobbyRegroupRow = React.useMemo(function()
		if v3 or not result2 then
			return nil
		end

		return React.createElement(Foundation.View, {
			tag = "anchor-bottom-center auto-none gui-object-defaults",
			Position = UDim2.new(
				0.5,
				0,
				1,
				-(20 + Constants.SQUAD_LOBBY_ACTION_BAR_HEIGHT + tokens.Gap.XXLarge)
			),
			Size = UDim2.new(1, 0, 0, yOffset2),
		}, {
			Row = React.createElement(SquadLobbyRegroupRow, { localUserId = localUserId }),
		})
	end, { result2, localUserId, tokens, yOffset2 })

	local squadLobbyLuckyRecommendationRow = React.useMemo(function()
		if not v2 then
			return nil
		end

		return React.createElement(Foundation.View, {
			tag = "anchor-bottom-center auto-none gui-object-defaults",
			Position = UDim2.new(
				0.5,
				0,
				1,
				-(20 + Constants.SQUAD_LOBBY_ACTION_BAR_HEIGHT + tokens.Gap.XXLarge)
			),
			Size = UDim2.new(1, 0, 0, yOffset2),
		}, {
			Row = React.createElement(SquadLobbyLuckyRecommendationRow),
		})
	end, { v2, tokens, yOffset2 })

	local squadLobbyVoiceChatMenu = React.useMemo(function()
		if state2 then
			return (React.createElement(
				Foundation.View,
				{
					Size = UDim2.new(1, 0, 1, 0),

					stateLayer = { affordance = StateLayerAffordance.None },
					onActivated = function()
						setState2(false)
					end,
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby--voice-chat-menu-backdrop"
						or nil,
				},
				{
					React.createElement(Foundation.ScrollView, {
						Size = UDim2.new(1, 0, 1, 0),
						Position = UDim2.new(0.5, 0, 0, 0),
						AnchorPoint = Vector2.new(0.5, 0),
						sizeConstraint = { MaxSize = Vector2.new(350, math.huge) },
						scroll = {
							AutomaticCanvasSize = Enum.AutomaticSize.Y,
							CanvasSize = UDim2.new(1, 0, 1, 0),
							ScrollingDirection = Enum.ScrollingDirection.Y,
						},
						layout = {
							FillDirection = Enum.FillDirection.Vertical,
							SortOrder = Enum.SortOrder.LayoutOrder,
						},
					}, {
						FlexibleSpace = React.createElement(Foundation.View, {
							Size = UDim2.new(1, 0, 0, yOffset),
							flexItem = { FlexMode = Enum.UIFlexMode.Fill },
							LayoutOrder = 1,
							stateLayer = { affordance = StateLayerAffordance.None },
							onActivated = function()
								setState2(false)
							end,
						}),
						Menu = React.createElement(Foundation.View, {
							Size = UDim2.new(1, 0, 1, 0),
							flexItem = { ItemLineAlignment = Enum.ItemLineAlignment.Center },
							AutomaticSize = Enum.AutomaticSize.Y,
							LayoutOrder = 2,
							padding = Vector2.new(tokens.Padding.XLarge, tokens.Padding.Medium),

							stateLayer = { affordance = StateLayerAffordance.None },

							onActivated = function() end,
							ZIndex = 3,
						}, {
							SquadLobbyVoiceChatMenu = React.createElement(SquadLobbyVoiceChatMenu, {
								openSquadVoiceChangers =
									if FFlagEnablePartyVoiceChangersInLua then props.openSquadVoiceChangers else nil,
							}),
						}),

						BottomPadding = React.createElement(Foundation.View, {
							Size = UDim2.new(1, 0, 0, yOffset),
							LayoutOrder = 3,
							stateLayer = { affordance = StateLayerAffordance.None },
							onActivated = function()
								setState2(false)
							end,
						}),
					}),
				}
			))
		end
		return nil
	end, { yOffset, state2, setState2, tokens })

	local userDropdownMenu = React.useMemo(function()
		if FFlagSquadMemberJoinDialogAndOverflowMenu then
			if state4 and userId then
				return (React.createElement(SquadLobbyJoinDialogContainer, {
					userId = userId,
					isInExperience = props.isInExperience,
					isWideMode = isWideMode,
					onClose = function()
						setUserId(nil)
						setState4(false)
					end,
					openViewProfile = props.openViewProfile,
				}))
			end
			return nil
		end
		if state4 and userId then
			return (React.createElement(SquadLobbyUserDropdownMenu, {
				userId = userId,
				isInExperience = props.isInExperience,
				onDismiss = function()
					setUserId(nil)
					setState4(false)
				end,
				openViewProfile = function()
					props.openViewProfile(userId)
				end,
				openSquadVoiceAbuseReport = props.openSquadVoiceAbuseReport,
				parentChannelId = result,
			}))
		end
		return nil
	end, {
		result,
		props.isInExperience,
		FFlagSquadMemberJoinDialogAndOverflowMenu and isWideMode,
		state4,
		setState4,
		props.openViewProfile,
		userId,
		setUserId,
	})

	React.useEffect(function()
		squadCoordinationExperienceJoinExperimentation.logExposure()
		if FFlagEnableSquadRegroupExperimentation then
			squadRegroupExperimentation.logExposure()
		end
		luckyRecommendationExperimentation.logExposure()
	end, {})

	local fragment = Roact.createFragment({
		SquadLobbyBanners = squadLobbyBanners,
		SquadLobbyUsersScrollingFrame = squadLobbyUsersScrollingFrame,
		SquadLobbyRegroupRow = squadLobbyRegroupRow,
		SquadLobbyLuckyRecommendationRow = squadLobbyLuckyRecommendationRow,
		SquadLobbyActionBar = squadLobbyActionBar,
		SquadLobbyVoiceChatMenu = squadLobbyVoiceChatMenu,
		UserDropdownMenu = userDropdownMenu,
	})

	if squadCoordinationExperienceJoinExperimentation.getIsSquadLobbySessionEnabled() then
		fragment = React.createElement(SquadLobbySessionProvider.Provider, nil, fragment)
	end

	return fragment
end

return SquadLobby