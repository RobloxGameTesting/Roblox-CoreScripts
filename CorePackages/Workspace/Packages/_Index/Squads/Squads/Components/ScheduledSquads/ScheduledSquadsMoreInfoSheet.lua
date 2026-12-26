local LocalizationService = game:GetService("LocalizationService")

local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local FFlagSquadsUseProfileFrameThumbnail = require(Squads.Flags.FFlagSquadsUseProfileFrameThumbnail)
local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local Types = require(parent.SquadsCore.Types)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore
local UserProfiles = require(parent.UserProfiles)

local UserProfileStore = UserProfiles.Stores.UserProfileStore

local Avatar = Foundation.Avatar
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View

local deleteScheduledSquad = require(parent.SquadsCore.Thunks).deleteScheduledSquad
local EventNames = require(parent.SquadsCore.EventNames)
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType
local subscribeToScheduledSquad = require(parent.SquadsCore.NetworkRequests).subscribeToScheduledSquad
local unsubscribeFromScheduledSquad = require(parent.SquadsCore.NetworkRequests).unsubscribeFromScheduledSquad
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId

local ScheduledSquadSheet = require(Squads.Components.ScheduledSquads.ScheduledSquadSheet)
local ScheduledSquadActionEnum = require(Squads.Enums.ScheduledSquadActionEnum)
local ScheduledSquadActionSourceEnum = require(Squads.Enums.ScheduledSquadActionSourceEnum)

local function ScheduledSquadsMoreInfoSheet(props)
	local dispatch = useDispatch()
	local userId = useLocalUserId()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local squadId = useCurrentSquadId()
	local store = useStore()
	local getConversationFromId = squadExternalContract.useGetConversationFromId(props.scheduledSquad.parentChannelId)

	local dateTime = DateTime.fromIsoDate(props.scheduledSquad.startTime)
	local v = dateTime and dateTime.UnixTimestamp < DateTime.now().UnixTimestamp

	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(props.scheduledSquad.subscribers)

	local result = React.useMemo(function()
		return Cryo.List.map(state2, function(p)
			return tostring(p.userId)
		end)
	end, { state2 })

	React.useEffect(function()
		setState2(props.scheduledSquad.subscribers)
	end, { props.scheduledSquad.subscribers })

	local flag = tostring(props.scheduledSquad.initiatorId) == tostring(userId)
	local result2 = React.useMemo(function()
		return flag or Cryo.List.findWhere(result, function(p)
			return p == tostring(userId)
		end) ~= nil
	end, { flag, userId, result })

	local state3, setState3 = React.useState({})
	local state4, setState4 = React.useState(true)

	local onClose = React.useCallback(function()
		setState(false)
		if props.onClose then
			props.onClose()
		end
	end, { props.onClose })

	local callback = React.useCallback(function()
		onClose()
		squadExternalContract.setSquadPrompt(store, {
			hideCancelButton = true,
			promptType = SquadPromptType.Error,
		})
	end, { onClose, squadExternalContract.setSquadPrompt, store })

	React.useEffect(
		function()
			setState4(true)
			UserProfileStore.get().fetchNamesByUserIds(
				Cryo.List.join(result, getConversationFromId and getConversationFromId.participants or {}),
				function(p)
					if p.status == "success" then
						local combinedNamesByUserId = {}
						for _, v in p.data do
							combinedNamesByUserId[v.userId] = v.names.getCombinedName(false)
						end
						setState3(combinedNamesByUserId)
						setState4(false)
					elseif p.status == "failed" then
						setState4(false)
						onClose()
						callback()
					end
				end
			)
		end,
		{
			onClose,
			callback,
			setState4,
			result,
			squadExternalContract.setSquadPrompt,
			store,
			getConversationFromId and getConversationFromId.participants or nil,
		}
	)

	local localization = useLocalization({
		deleteText = "Feature.Squads.Action.Delete",
		dontJoinText = "Feature.Squads.Action.DontJoin",
		editText = "Feature.Squads.Action.Edit",
		goingText = "Feature.Squads.Description.Going",
		joinText = "Feature.Squads.Action.Join",
		notGoingText = "Feature.Squads.Description.NotGoing",
		partyText = "Feature.Squads.Label.Party",
		usersPartyText = {
			"Feature.Squads.Label.UsersParty",
			displayName = state3[tostring(props.scheduledSquad.initiatorId)],
		},
		willYouJoinScheduledPartyText = {
			"Feature.Squads.Label.WillYouJoinScheduledParty",
			displayName = state3[tostring(props.scheduledSquad.initiatorId)],
		},
	})

	local children = React.useMemo(function()
		local children = {}

		for _, state in state2 do
			local text = `--social-squad-scheduled-party-info-sheet--going-user-{state.userId}`
			table.insert(
				children,
				React.createElement(View, {
					tag = "size-full-0 auto-y row align-x-left align-y-center gap-small",
					testId = if FFlagSquadsEnableFoundationTestIds then text else nil,
				}, {
					Avatar = React.createElement(Avatar, {
						LayoutOrder = 1,
						userId = state.userId,
						includeProfileFrame = FFlagSquadsUseProfileFrameThumbnail,
						testId = if FFlagSquadsEnableFoundationTestIds then `{text}--avatar` else nil,
					}),
					DisplayName = React.createElement(Text, {
						LayoutOrder = 2,
						Text = state3[tostring(state.userId)],
						tag = "auto-xy fill text-truncate-end text-title-medium text-align-x-left",
						testId = if FFlagSquadsEnableFoundationTestIds then `{text}--name` else nil,
					}),
				})
			)
		end

		return children
	end, { state3, state2 })

	local children2 = React.useMemo(function()
		local children = {}

		if getConversationFromId and getConversationFromId.participants then
			local set = Cryo.List.toSet(result)

			for _, userId in getConversationFromId.participants do
				if not set[tostring(userId)] then
					local text = `--social-squad-scheduled-party-info-sheet--not-going-user-{userId}`
					table.insert(
						children,
						React.createElement(View, {
							tag = "size-full-0 auto-y row align-x-left align-y-center gap-small padding-y-small",
							testId = if FFlagSquadsEnableFoundationTestIds then text else nil,
						}, {
							Avatar = React.createElement(Avatar, {
								LayoutOrder = 1,
								userId = userId,
								includeProfileFrame = FFlagSquadsUseProfileFrameThumbnail,
								testId = if FFlagSquadsEnableFoundationTestIds then `{text}--avatar` else nil,
							}),
							DisplayName = React.createElement(Text, {
								LayoutOrder = 2,
								Text = state3[tostring(userId)],
								tag = "auto-xy fill text-truncate-end text-title-medium text-align-x-left",
								testId = if FFlagSquadsEnableFoundationTestIds then `{text}--name` else nil,
							}),
						})
					)
				end
			end
		end

		return children
	end, { state3, result, getConversationFromId and getConversationFromId.participants })

	local onActivated = React.useCallback(
		function()
			onClose()
			dispatch(deleteScheduledSquad(props.scheduledSquad.scheduledGroupUpId, squadExternalContract.setSquadPrompt))

			squadExternalContract.fireSquadAnalytics(EventNames.ScheduledSquadAction, {
				actionType = ScheduledSquadActionEnum.Delete,
				conversationId = props.scheduledSquad.parentChannelId,
				scheduledSquadId = props.scheduledSquad.scheduledGroupUpId,
				source = ScheduledSquadActionSourceEnum.ScheduledSquadsMoreInfoSheet,
				squadId = squadId,
				squadLocation = squadExternalContract.squadLocation,
			})
		end,
		{
			squadId,
			onClose,
			props.scheduledSquad.parentChannelId,
			props.scheduledSquad.scheduledGroupUpId,
			squadExternalContract.fireSquadAnalytics,
			squadExternalContract.setSquadPrompt,
			squadExternalContract.squadLocation,
			store,
		}
	)

	local function fn()
		setState2(Cryo.List.filter(state2, function(p)
			return tostring(p.userId) ~= tostring(userId)
		end))
	end

	local function fn2()
		setState2(Cryo.List.join(state2, { { userId = tostring(userId) } }))
	end

	local onActivated2 = React.useCallback(
		function()
			if result2 then
				unsubscribeFromScheduledSquad(
					{ scheduledGroupUpId = props.scheduledSquad.scheduledGroupUpId },
					fn,
					callback
				)
			else
				subscribeToScheduledSquad(
					{ scheduledGroupUpId = props.scheduledSquad.scheduledGroupUpId },
					fn2,
					callback
				)
			end

			onClose()
			squadExternalContract.fireSquadAnalytics(EventNames.ScheduledSquadAction, {
				actionType =
					if result2 then ScheduledSquadActionEnum.Unsubscribe else ScheduledSquadActionEnum.Subscribe,
				conversationId = props.scheduledSquad.parentChannelId,
				scheduledSquadId = props.scheduledSquad.scheduledGroupUpId,
				source = ScheduledSquadActionSourceEnum.ScheduledSquadsMoreInfoSheet,
				squadId = squadId,
				squadLocation = squadExternalContract.squadLocation,
			})
		end,
		{
			result2,
			squadExternalContract.squadLocation,
			squadId,
			props.scheduledSquad,
			squadExternalContract.fireSquadAnalytics,
			onClose,
			callback,
			fn,
			fn2,
			squadId,
		}
	)

	local onActivated3 = React.useCallback(
		function()
			setState(true)

			squadExternalContract.fireSquadAnalytics(EventNames.ScheduledSquadAction, {
				actionType = ScheduledSquadActionEnum.Edit,
				conversationId = props.scheduledSquad.parentChannelId,
				scheduledSquadId = props.scheduledSquad.scheduledGroupUpId,
				source = ScheduledSquadActionSourceEnum.ScheduledSquadsMoreInfoSheet,
				squadId = squadId,
				squadLocation = squadExternalContract.squadLocation,
			})
		end,
		{
			squadId,
			props.scheduledSquad,
			squadExternalContract.fireSquadAnalytics,
			squadExternalContract.squadLocation,
		}
	)

	if state then
		return React.createElement(ScheduledSquadSheet, {
			isOpen = props.isOpen,
			onClose = onClose,
			scheduledSquad = props.scheduledSquad,
			snapPoints = { 0.4, 0.7 },
		})
	end
	return (React.createElement(Sheet.Root, {
		onClose = onClose,
		isOpen = props.isOpen,
		preferCenterSheet = true,
		snapPoints = { 0.4, 0.7 },
		testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-scheduled-party-info-sheet" or nil,
	}, {
		Header = React.createElement(Sheet.Header, {}, {
			View = React.createElement(
				View,
				{ tag = "size-full-0 auto-y col" },
				{
					ScheduledSquadTitle = React.createElement(Text, {
						LayoutOrder = 1,
						Text = if not v and result2 then localization.usersPartyText
							elseif not v and not result2 then localization.willYouJoinScheduledPartyText
							else localization.partyText,
						tag = "size-full-0 auto-y text-heading-medium text-align-x-left text-truncate-end",
						testId = FFlagSquadsEnableFoundationTestIds
							and "--social-squad-scheduled-party-info-sheet--title"
							or nil,
					}),
					DateTime = React.createElement(Text, {
						LayoutOrder = 2,
						Text = if dateTime
							then dateTime:FormatLocalTime(
								"LLL",
								LocalizationService.RobloxLocaleId
							)
							else "",
						tag = "size-full-0 auto-y text-body-medium text-align-x-left",

						testId = FFlagSquadsEnableFoundationTestIds
							and "--social-squad-scheduled-party-info-sheet--date-time"
							or nil,
					}),
				}
			),
		}),
		Content = React.createElement(Sheet.Content, {}, {
			Loading = if state4
				then React.createElement(Foundation.Loading, {
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-scheduled-party-info-sheet--loading"
						or nil,
				})
				else nil,

			View = if not state4
				then React.createElement(
					View,
					{ tag = "size-full-0 auto-y col gap-small padding-y-small" },
					{
						SubscribedUsersText = React.createElement(Text, {
							LayoutOrder = 1,
							Text = `{localization.goingText}`,
							tag = "size-full-0 auto-y content-emphasis text-align-x-left",
							testId = FFlagSquadsEnableFoundationTestIds
								and "--social-squad-scheduled-party-info-sheet--going-label"
								or nil,
						}),
						SubscribedUsers = React.createElement(
							View,
							{ LayoutOrder = 2, tag = "size-full-0 auto-y col gap-small" },
							unpack(children)
						),
						NotSubscribedUsersText = React.createElement(Text, {
							LayoutOrder = 3,
							Text = `{localization.notGoingText}`,
							tag = "size-full-0 auto-y content-emphasis text-align-x-left",
							testId = FFlagSquadsEnableFoundationTestIds
								and "--social-squad-scheduled-party-info-sheet--not-going-label"
								or nil,
						}),
						NotSubscribedUsers = React.createElement(
							View,
							{ LayoutOrder = 4, tag = "size-full-0 auto-y col gap-small" },
							unpack(children2)
						),
					}
				)
				else nil,
		}),

		Actions = if not v
			then React.createElement(Sheet.Actions, {}, {
				React.createElement(
					View,
					{ tag = "size-full-0 auto-y col gap-small" },
					{
						JoinButton = if not flag and not result2
							then React.createElement(Button, {
								LayoutOrder = 1,
								onActivated = onActivated2,
								text = localization.joinText,
								variant = ButtonVariant.Emphasis,
								width = UDim.new(1, 0),
								testId = FFlagSquadsEnableFoundationTestIds
									and "--social-squad-scheduled-party-info-sheet--join-button"
									or nil,
							})
							else nil,

						DontJoinButton = if not flag and result2
							then React.createElement(Button, {
								LayoutOrder = 2,
								onActivated = onActivated2,
								text = localization.dontJoinText,
								variant = ButtonVariant.Standard,
								width = UDim.new(1, 0),
								testId = FFlagSquadsEnableFoundationTestIds
									and "--social-squad-scheduled-party-info-sheet--dont-join-button"
									or nil,
							})
							else nil,

						EditButton = if flag
							then React.createElement(Button, {
								LayoutOrder = 3,
								onActivated = onActivated3,
								text = localization.editText,
								variant = ButtonVariant.Standard,
								width = UDim.new(1, 0),
								testId = FFlagSquadsEnableFoundationTestIds
									and "--social-squad-scheduled-party-info-sheet--edit-button"
									or nil,
							})
							else nil,

						DeleteButton = if flag
							then React.createElement(Button, {
								LayoutOrder = 4,
								onActivated = onActivated,
								text = localization.deleteText,
								variant = ButtonVariant.Alert,
								width = UDim.new(1, 0),
								testId = FFlagSquadsEnableFoundationTestIds
									and "--social-squad-scheduled-party-info-sheet--delete-button"
									or nil,
							})
							else nil,
					}
				),
			})
			else nil,
	}))
end

return ScheduledSquadsMoreInfoSheet