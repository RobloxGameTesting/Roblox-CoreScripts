local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local Logger = require(Squads.Logger)
local dependencies = require(Squads.dependencies)
local React = dependencies.React
local Foundation = dependencies.Foundation
local useLocalization = dependencies.Hooks.useLocalization
local useSelector = dependencies.Hooks.useSelector
local useDispatch = dependencies.Hooks.useDispatch
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId
local ButtonSize = Foundation.Enums.ButtonSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local Image = Foundation.Image
local Enums = require(parent.SquadsCore.Enums)

local getRbxthumbWithTypeSizeAndOptions = require(parent.UserLib).Utils.getRbxthumbWithTypeSizeAndOptions
local constants = require(parent.UserLib).Utils.Constants

local CreateExperienceInvite = require(Squads.Thunks.CreateExperienceInvite)
local useIsExperienceInviteRetryBlocked = require(parent.SquadsCore.Hooks).useIsExperienceInviteRetryBlocked

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local EventNames = require(parent.SquadsCore.EventNames)
local SquadToastActionsAndStates = Enums.SquadToastActionsAndStates
local SquadExperienceInviteSource = Enums.SquadExperienceInviteSource
local SquadRegroupEntryPoint = Enums.SquadRegroupEntryPoint

local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local sizefull0texttruncateend = game:DefineFastFlag("RegroupTextTruncationFix", false)
local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)
local fFlagUseSignalsForSquadExperienceInvite = dependencies.SharedFlags.FFlagUseSignalsForSquadExperienceInvite
local GetSquadExperienceInviteStore = require(parent.SquadsCore.Stores).GetSquadExperienceInviteStore
local useSignalState = require(parent.SignalsReact).useSignalState
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local function SquadLobbyRegroupRow(props)
	local dispatch = useDispatch()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local localization = useLocalization({
		Title = "Notifications.SquadRegroupPrompt.ToastLabel.ContinuePlayingTogether",
		Body = "Notifications.SquadRegroupPrompt.ToastLabel.JoinANewServer",
		Join = "Notifications.SquadRegroupPrompt.ToastAction.Join",
	})

	local callback = React.useCallback(function(p)
		return p.Squad and p.Squad.Squad and p.Squad.Squad.currentExperienceInvite
	end, {})

	local isDisabled
	if fFlagUseSignalsForSquadExperienceInvite then
		isDisabled = useSignalState(GetSquadExperienceInviteStore(false).getHasCurrentExperienceInvite)
	else
		isDisabled = useSelector(callback) ~= nil
	end
	local squadId = useCurrentSquadId()
	local isExperienceInviteRetryBlocked = useIsExperienceInviteRetryBlocked(squadId)

	local getPresenceByUserId = useGetPresenceByUserId(tostring(props.localUserId))
	local rootPlaceId =
		if getPresenceByUserId and getPresenceByUserId.rootPlaceId ~= "" then getPresenceByUserId.rootPlaceId else nil

	local id
	if getPresenceByUserId and getPresenceByUserId.universeId ~= "" then
		id = getPresenceByUserId.universeId
	elseif getPresenceByUserId and getPresenceByUserId.gameId ~= "" then
		id = getPresenceByUserId.gameId
	end

	local rbxthumb
	if id ~= nil then
		rbxthumb = getRbxthumbWithTypeSizeAndOptions(
			tostring(id),
			constants.RbxthumbTypes.GameIcon,
			150,
			false
		)
	end

	return React.createElement(Foundation.View, {
		tag = "align-y-center row auto-none size-full radius-medium gap-medium gui-object-defaults padding-x-xlarge padding-y-medium",
		testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-regroup-row" or nil,
	}, {
		Thumbnail = if rbxthumb
			then React.createElement(Image, {
				tag = "radius-small bg-surface-100 size-1000",
				LayoutOrder = 1,
				Image = rbxthumb,
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-regroup-row--thumbnail" or nil,
			})
			else nil,

		TextContainer = React.createElement(
			Foundation.View,
			{ tag = "auto-y fill col gap-xsmall align-x-left gui-object-defaults", LayoutOrder = 2 },
			{
				Title = React.createElement(Foundation.Text, {
					tag = {
						["auto-y text-align-x-left text-no-wrap text-title-medium content-emphasis"] = true,
						["size-full-0 text-truncate-end"] = sizefull0texttruncateend,
					},
					LayoutOrder = 1,
					Text = localization.Title,
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-regroup-row--title" or nil,
				}),
				Body = React.createElement(Foundation.Text, {
					tag = {
						["auto-y content-default text-body-medium text-align-x-left text-no-wrap gui-object-defaults"] = true,
						["size-full-0 text-truncate-end"] = sizefull0texttruncateend,
					},
					LayoutOrder = 2,
					Text = localization.Body,
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-regroup-row--body" or nil,
				}),
			}
		),

		JoinButton = React.createElement(Foundation.Button, {
			LayoutOrder = 3,
			text = localization.Join,
			size = ButtonSize.Medium,
			variant = ButtonVariant.Standard,
			isDisabled = isDisabled or isExperienceInviteRetryBlocked,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-regroup-row--join-button" or nil,

			onActivated = React.useCallback(
				function()
					if rootPlaceId == nil then
						Logger:warning(
							"SquadRegroupEventReceiver: Join clicked but rootPlaceId is missing from local presence"
						)
					else
						dispatch(
							CreateExperienceInvite(
								tostring(rootPlaceId),
								squadExternalContract,
								SquadExperienceInviteSource.Regroup
							)
						):andThen(function(experienceInviteId)
							squadExternalContract.fireSquadAnalytics(EventNames.SquadRegroupButtonClicked, {
								clientTimestamp = os.time(),
								squadId = squadId,
								initiatorId = props.localUserId,
								gameInstanceId = getPresenceByUserId and getPresenceByUserId.gameId,
								rootPlaceId = getPresenceByUserId and getPresenceByUserId.rootPlaceId,
								placeId = getPresenceByUserId and getPresenceByUserId.placeId,
								universeId = getPresenceByUserId and getPresenceByUserId.universeId,
								playSessionId = RbxAnalyticsService:GetPlaySessionId(),
								experienceInviteId = experienceInviteId,
								button = SquadToastActionsAndStates.RegroupJoin,
								entryPoint = SquadRegroupEntryPoint.SquadLobbyButton,
							})
						end)
					end
				end,
				{
					dispatch,
					CreateExperienceInvite,
					rootPlaceId,
					squadExternalContract,
					squadId,
					props.localUserId,
					getPresenceByUserId,
				}
			),
		}),
	})
end

return SquadLobbyRegroupRow