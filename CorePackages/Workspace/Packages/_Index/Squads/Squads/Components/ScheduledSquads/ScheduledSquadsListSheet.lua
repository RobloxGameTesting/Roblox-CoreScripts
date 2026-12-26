local LocalizationService = game:GetService("LocalizationService")

local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local Types = require(parent.SquadsCore.Types)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore

local AvatarGroup = Foundation.AvatarGroup
local AvatarGroupType = Foundation.Enums.AvatarGroupType
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local Loading = Foundation.Loading
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local getSubscribedScheduledSquads = require(parent.SquadsCore.NetworkRequests).getSubscribedScheduledSquads
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType
local EventNames = require(parent.SquadsCore.EventNames)
local subscribeToScheduledSquad = require(parent.SquadsCore.NetworkRequests).subscribeToScheduledSquad
local unsubscribeFromScheduledSquad = require(parent.SquadsCore.NetworkRequests).unsubscribeFromScheduledSquad
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId

local ScheduledSquadActionEnum = require(Squads.Enums.ScheduledSquadActionEnum)
local ScheduledSquadActionSourceEnum = require(Squads.Enums.ScheduledSquadActionSourceEnum)

local function ScheduledSquadsListSheet(p)
	local userId = useLocalUserId()
	local navigation = useNavigation()
	local tokens = useTokens()
	local store = useStore()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local squadId = useCurrentSquadId()

	local localization = useLocalization({
		editText = "Feature.Squads.Action.Edit",
		goingText = "Feature.Squads.Description.Going",
		interestedText = "Feature.Squads.Description.Interested",
		noScheduledSquadsText = "Feature.Squads.Description.YouHaveNoScheduledParties",
		scheduledPartyText = "Feature.Squads.Label.ScheduledParty",
		upcomingPartiesText = "Feature.Squads.Label.UpcomingParties",
	})

	local state, setState = React.useState(true)
	local state2, setState2 = React.useState({})

	local onClose = React.useCallback(function()
		if p.onClose then
			p.onClose()
		end
	end, { p.onClose })

	React.useEffect(
		function()
			if p.isOpen then
				getSubscribedScheduledSquads(function(p)
					setState(false)
					setState2(p.scheduledGroupUps)
				end, function()
					squadExternalContract.setSquadPrompt(store, {
						hideCancelButton = true,
						promptType = SquadPromptType.Error,
					})
					onClose()
				end)
			end
		end,
		{
			getSubscribedScheduledSquads,
			p.isOpen,
			onClose,
			setState,
			setState2,
			squadExternalContract.setSquadPrompt,
			store,
		}
	)

	local callback = React.useCallback(function()
		squadExternalContract.setSquadPrompt(store, {
			hideCancelButton = true,
			promptType = SquadPromptType.Error,
		})
	end, { squadExternalContract.setSquadPrompt, store })

	local children = React.useMemo(function()
		local children = {}

		for k, additionalInfo in state2 do
			local flag = tostring(additionalInfo.initiatorId) == tostring(userId)

			local mapped = Cryo.List.map(additionalInfo.subscribers, function(subscriber)
				return subscriber.userId
			end)

			local v = flag or Cryo.List.findWhere(mapped, function(p)
				return tostring(p) == tostring(userId)
			end) ~= nil

			local dateTime = DateTime.fromIsoDate(additionalInfo.startTime)
			local text = `--social-squad-scheduled-parties-list-sheet--item-{additionalInfo.scheduledGroupUpId}`

			table.insert(
				children,
				React.createElement(View, {
					LayoutOrder = #children + 1,
					onActivated = function()
						onClose()
						navigation.navigate("ChatConversation", { conversationId = additionalInfo.parentChannelId })

						squadExternalContract.fireSquadAnalytics(EventNames.ScheduledSquadAction, {
							actionType = ScheduledSquadActionEnum.NavigateToAssociatedChat,
							conversationId = additionalInfo.parentChannelId,
							scheduledSquadId = additionalInfo.scheduledGroupUpId,
							source = ScheduledSquadActionSourceEnum.SubscribedScheduledSquadsListSheet,
							squadId = squadId,
							squadLocation = squadExternalContract.squadLocation,
						})
					end,
					tag = "size-full-0 auto-y col gap-xsmall radius-large padding-y-small padding-x-medium",
					testId = if FFlagSquadsEnableFoundationTestIds then text else nil,
				}, {
					TitleText = React.createElement(Text, {
						LayoutOrder = 1,
						tag = "size-full-0 auto-y text-title-large text-align-x-left text-truncate-end",
						Text = localization.scheduledPartyText,
						testId = if FFlagSquadsEnableFoundationTestIds then `{text}--title` else nil,
					}),
					DateTimeText = React.createElement(Text, {
						LayoutOrder = 2,
						tag = "size-full-0 auto-y text-body-medium text-align-x-left text-truncate-end",
						Text =
							if dateTime then dateTime:FormatLocalTime("LLL", LocalizationService.RobloxLocaleId) else "",

						testId = if FFlagSquadsEnableFoundationTestIds then `{text}--date-time` else nil,
					}),
					SubscribedContainer = React.createElement(
						View,
						{
							LayoutOrder = 3,
							tag = "size-full-0 auto-y row gap-small padding-y-xsmall align-y-center align-x-left",
						},
						{
							AvatarGroup = React.createElement(AvatarGroup, {
								avatars = mapped,
								backplateStyle = {
									Color3 = tokens.Color.Shift.Shift_200.Color3,
									Transparency = tokens.Color.Shift.Shift_200.Transparency,
								},
								LayoutOrder = 1,
								max = 3,
								type = AvatarGroupType.Stacked,
								size = InputSize.XSmall,
								testId = if FFlagSquadsEnableFoundationTestIds then `{text}--avatar-group` else nil,
							}),
							NumberSubscribed = React.createElement(Text, {
								LayoutOrder = 2,
								tag = "size-full-0 auto-y text-caption-medium text-align-x-left",
								Text = `{localization.goingText}`,
								testId = if FFlagSquadsEnableFoundationTestIds then `{text}--going-label` else nil,
							}),
						}
					),
					ActionButton = React.createElement(Button, {
						LayoutOrder = 4,
						testId = if FFlagSquadsEnableFoundationTestIds then `{text}--action-button` else nil,
						onActivated = function()
							if flag then
								onClose()
								squadExternalContract.setSquadPrompt(store, {
									additionalInfo = additionalInfo,
									conversationId = additionalInfo.parentChannelId,
									promptType = SquadPromptType.ScheduleSquad,
								})
							elseif v then
								unsubscribeFromScheduledSquad(
									{ scheduledGroupUpId = additionalInfo.scheduledGroupUpId },
									function()
										local joined = Cryo.Dictionary.join(additionalInfo, {
											subscribers = Cryo.List.filter(
												additionalInfo.subscribers,
												function(subscriber)
													return tostring(subscriber.userId) ~= tostring(userId)
												end
											),
										})
										setState2(Cryo.List.replaceIndex(state2, k, joined))
									end,
									callback
								)
							else
								subscribeToScheduledSquad(
									{ scheduledGroupUpId = additionalInfo.scheduledGroupUpId },
									function()
										local joined = Cryo.Dictionary.join(additionalInfo, {
											subscribers = Cryo.List.join(additionalInfo.subscribers, {
												{ userId = userId },
											}),
										})
										setState2(Cryo.List.replaceIndex(state2, k, joined))
									end,
									callback
								)
							end

							squadExternalContract.fireSquadAnalytics(EventNames.ScheduledSquadAction, {
								actionType = if flag then ScheduledSquadActionEnum.Edit
									elseif v then ScheduledSquadActionEnum.Unsubscribe
									else ScheduledSquadActionEnum.Subscribe,
								conversationId = additionalInfo.parentChannelId,
								scheduledSquadId = additionalInfo.scheduledGroupUpId,
								source = ScheduledSquadActionSourceEnum.SubscribedScheduledSquadsListSheet,
								squadId = squadId,
								squadLocation = squadExternalContract.squadLocation,
							})
						end,
						text = if flag then localization.editText else localization.interestedText,
						variant = if flag or v then ButtonVariant.Standard else ButtonVariant.Emphasis,
						width = UDim.new(1, 0),
					}),
				})
			)
		end

		return children
	end, { state2, onClose, callback })

	return React.createElement(Sheet.Root, {
		onClose = onClose,
		isOpen = p.isOpen,
		preferCenterSheet = true,
		snapPoints = { 0.4, 0.7 },
		testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-scheduled-parties-list-sheet" or nil,
	}, {
		Header = React.createElement(Sheet.Header, {}, {
			Title = React.createElement(Text, {
				LayoutOrder = 1,
				Text = localization.upcomingPartiesText,
				tag = "size-full-0 auto-y text-wrap text-heading-medium text-align-x-left",
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-scheduled-parties-list-sheet--title"
					or nil,
			}),
		}),
		Content = React.createElement(Sheet.Content, {}, {
			Loading = if state
				then React.createElement(Loading, {
					testId = FFlagSquadsEnableFoundationTestIds
						and "--social-squad-scheduled-parties-list-sheet--loading"
						or nil,
				})
				else nil,

			ScheduledSquadsList = if not state and #Cryo.Dictionary.keys(state2) > 0
				then React.createElement(
					View,
					{ tag = "auto-y size-full-0 col gap-xsmall" },
					unpack(children)
				)
				else nil,

			NoUpcomingScheduledSquads = if not state and #Cryo.Dictionary.keys(state2) == 0
				then React.createElement(Text, {
					Text = localization.noScheduledSquadsText,
					tag = "size-full-0 auto-y text-label-medium text-align-x-left",
					testId = FFlagSquadsEnableFoundationTestIds
						and "--social-squad-scheduled-parties-list-sheet--empty-label"
						or nil,
				})
				else nil,
		}),
	})
end

return ScheduledSquadsListSheet