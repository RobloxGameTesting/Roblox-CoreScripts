local LocalizationService = game:GetService("LocalizationService")

local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local Types = require(parent.SquadsCore.Types)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation
local UserProfiles = require(parent.UserProfiles)

local UserProfileStore = UserProfiles.Stores.UserProfileStore

local AvatarGroup = Foundation.AvatarGroup
local AvatarGroupType = Foundation.Enums.AvatarGroupType
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens

local ScheduledSquadActionEnum = require(parent.Squads.Enums).ScheduledSquadActionEnum
local ScheduledSquadActionSourceEnum = require(parent.Squads.Enums).ScheduledSquadActionSourceEnum
local ScheduledSquadsMoreInfoSheet = require(parent.Squads.Components).ScheduledSquadsMoreInfoSheet
local SquadButtonSourceEnum = require(parent.Squads.Enums).SquadButtonSourceEnum
local SquadComponentAccessWrapper = require(parent.Squads.Components).SquadComponentAccessWrapper
local SquadJoinButton = require(parent.Squads.Components).SquadJoinButton

local GetScheduledSquadsStore = require(parent.SquadsCore.Stores).GetScheduledSquadsStore
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local EventNames = require(parent.SquadsCore.EventNames)
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId
local useScheduledSquad = require(parent.SquadsCore.Hooks).useScheduledSquad

local defineFastInt = game:DefineFastInt("ScheduledSquadJustStartedThreshold", 300)

local function ScheduledSquadCard(props)
	local tokens = useTokens()
	local navigation = useNavigation()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local squadId = useCurrentSquadId()

	local flag = props.startTime == nil
	local isOpen, setIsOpen = React.useState(false)
	local state, setState = React.useState(true)
	local state2, setState2 = React.useState(true)
	local displayName, setDisplayName = React.useState("")
	local scheduledSquad = useScheduledSquad(props.scheduledGroupUpId)

	local dateTime = React.useMemo(function()
		return if props.startTime then DateTime.fromIsoDate(props.startTime) else nil
	end, { props.startTime })
	local result = React.useMemo(function()
		return dateTime and dateTime.UnixTimestamp < DateTime.now().UnixTimestamp
	end, { dateTime })
	local result2 = React.useMemo(function()
		return dateTime
			and dateTime.UnixTimestamp <= DateTime.now().UnixTimestamp
			and DateTime.now().UnixTimestamp - dateTime.UnixTimestamp < defineFastInt
	end, { dateTime })

	local avatars = React.useMemo(function()
		return Cryo.List.map((scheduledSquad or props).subscribers, function(subscriber)
			return subscriber.userId
		end)
	end, { scheduledSquad, props })

	React.useEffect(function()
		if flag or result then
			setState2(false)
		else
			GetScheduledSquadsStore(false).fetchAndCacheScheduledSquadStatus(props.scheduledGroupUpId, function()
				setState2(false)
			end)
		end
	end, { flag, result, props.scheduledGroupUpId })

	React.useEffect(
		function()
			if flag or result then
				setState(false)
			else
				UserProfileStore.get().fetchNamesByUserIds({
					tostring(if scheduledSquad then scheduledSquad.initiatorId else props.initiatorId),
				}, function(p)
					local status, data = p.status, p.data
					if status == "success" then
						setDisplayName(data[1].names.getDisplayName(false))
						setState(false)
					elseif status == "failed" then
						setState(false)
					end
				end)
			end
		end,
		{
			props and props.initiatorId,
			flag,
			result,
			scheduledSquad and scheduledSquad.initiatorId,
		}
	)

	local localization = useLocalization({
		deletedScheduledPartyText = "Feature.Squads.Label.DeletedScheduledParty",
		goingText = "Feature.Squads.Description.Going",
		partyText = "Feature.Squads.Label.Party",
		scheduledPartyText = "Feature.Squads.Label.ScheduledParty",
		usersPartyText = { "Feature.Squads.Label.UsersParty", displayName = displayName },
	})

	local text = if dateTime then dateTime:FormatLocalTime("llll", LocalizationService.RobloxLocaleId) else ""

	local onActivated = React.useCallback(
		function()
			setIsOpen(true)

			squadExternalContract.fireSquadAnalytics(EventNames.ScheduledSquadAction, {
				actionType = ScheduledSquadActionEnum.SeeMoreDetails,
				conversationId = props.parentChannelId,
				scheduledSquadId =
					if scheduledSquad then scheduledSquad.scheduledGroupUpId else props.scheduledGroupUpId,
				source = ScheduledSquadActionSourceEnum.ScheduledSquadCard,
				squadId = squadId,
				squadLocation = squadExternalContract.squadLocation,
			})
		end,
		{
			squadId,
			props and props.scheduledGroupUpId,
			props.parentChannelId,
			scheduledSquad and scheduledSquad.scheduledGroupUpId,
			setIsOpen,
			squadExternalContract.fireSquadAnalytics,
			squadExternalContract.squadLocation,
		}
	)

	local onClose = React.useCallback(function()
		setIsOpen(false)
	end, { setIsOpen })

	local onActivated2 = React.useCallback(function()
		navigation.navigate("SquadLobby", {
			conversationId = props.parentChannelId,
			extraParams = { scheduledGroupUpId = tostring(props.scheduledGroupUpId) },
		})
	end, { navigation.navigate, props.parentChannelId, props.scheduledGroupUpId })

	if state or state2 then
		return React.createElement(Foundation.View, { tag = "size-full-800" }, {
			Skeleton = React.createElement(Foundation.Skeleton, {
				Size = UDim2.new(0, 280, 0, tokens.Size.Size_2500),
				radius = Foundation.Enums.Radius.Large,
			}),
		})
	end

	return React.createElement(Foundation.View, {
		onActivated = onActivated,
		Size = UDim2.new(0, 280, 0, 0),
		tag = "auto-y bg-shift-200 radius-large col padding-y-medium padding-x-large align-x-center gap-medium flex-fill",
	}, {
		TextContainer = React.createElement(
			Foundation.View,
			{ LayoutOrder = 1, tag = "auto-y size-full-0 col gap-xsmall" },
			{
				Title = React.createElement(Foundation.Text, {
					LayoutOrder = 1,
					tag = "auto-y size-full-0 text-title-large text-align-x-left content-emphasis text-wrap",
					Text = if flag then localization.deletedScheduledPartyText
						elseif result then localization.partyText
						else localization.usersPartyText,
				}),
				Date = if not flag
					then React.createElement(Foundation.Text, {
						LayoutOrder = 2,
						tag = "auto-y size-full-0 text-body-medium text-align-x-left content-default text-wrap",
						Text = text,
					})
					else nil,
			}
		),

		Interested = if not flag
			then React.createElement(
				Foundation.View,
				{ LayoutOrder = 2, tag = "row size-full-0 auto-y gap-small align-x-left align-y-center" },
				{
					AvatarGroup = React.createElement(AvatarGroup, {
						avatars = avatars,
						backplateStyle = {
							Color3 = tokens.Color.Shift.Shift_200.Color3,
							Transparency = tokens.Color.Shift.Shift_200.Transparency,
						},
						LayoutOrder = 1,
						max = 4,
						size = InputSize.XSmall,
						type = AvatarGroupType.Stacked,
					}),
					InterestedCount = React.createElement(Foundation.Text, {
						LayoutOrder = 2,
						tag = "auto-xy text-body-medium content-default",
						Text = `{localization.goingText}`,
					}),
				}
			)
			else nil,

		JoinButton = if result2
			then React.createElement(SquadComponentAccessWrapper, { parentChannelId = props.parentChannelId }, {
				React.createElement(SquadJoinButton, {
					conversationId = props.parentChannelId,
					isFullWidth = true,
					isInCard = true,
					layoutOrder = 3,
					onActivated = onActivated2,
					shouldAnimate = false,
					squadButtonSource = SquadButtonSourceEnum.ScheduledSquadCard,
					squadLocation = squadExternalContract.squadLocation,
				}),
			})
			else nil,

		Sheet = if not flag
			then React.createElement(ScheduledSquadsMoreInfoSheet, {
				isOpen = isOpen,
				onClose = onClose,
				scheduledSquad = scheduledSquad or props,
			})
			else nil,
	})
end

return ScheduledSquadCard