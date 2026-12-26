local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local GuiService = game:GetService("GuiService")

local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local UserProfiles = require(parent.UserProfiles)
local formatUsername = UserProfiles.Formatters.formatUsername

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local ControlState = Foundation.Enums.ControlState
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local InputSize = Foundation.Enums.InputSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View

local ConnectButton = require(PeopleReactView.Components.Card.ConnectButton)

local PersonButtonConfigs = require(PeopleReactView.Configs.PersonButtonConfigs)
local useGetPeopleService = require(PeopleReactView.Hooks.useGetPeopleService)
local useInExperienceCombinedName = require(PeopleReactView.Hooks.useInExperienceCombinedName)
local useIsComponentInputEnded = require(PeopleReactView.Hooks.useIsComponentInputEnded)

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local SharedFlags = require(parent.SharedFlags)
local FFlagAddIEMProfilePage = SharedFlags.FFlagAddIEMProfilePage
local FFlagSideSheetOpenPeoplePage = SharedFlags.FFlagSideSheetOpenPeoplePage

local function CardDetails(props)
	local ref = React.useRef(nil)

	local PeopleAnalyticsManager = if FFlagAddIEMProfilePage then useGetPeopleService("PeopleAnalyticsManager") else nil

	local SettingsHubService = if FFlagAddIEMProfilePage then useGetPeopleService("SettingsHubService") else nil

	local text = useInExperienceCombinedName(props.person.UserId, props.person.DisplayName)

	local isComponentInputEnded = useIsComponentInputEnded(ref)

	local state, setState = React.useState(false)

	local onStateChanged = React.useCallback(function(p)
		setState(p == ControlState.Hover or p == ControlState.Pressed)
	end, {})

	local personButtonConfig, icon, isDisabled, onActivated
	if not FFlagSideSheetOpenPeoplePage then
		local FriendStatusStore = useGetPeopleService("FriendStatusStore")
		local Constants = useGetPeopleService("Constants")

		local personButtonConfigs = PersonButtonConfigs(props.person.UserId)

		personButtonConfig = React.useMemo(function()
			return personButtonConfigs[Constants.PERSON_BUTTONS.ADD_FRIEND]
		end, { personButtonConfigs })

		local signalState = SignalsReact.useSignalState(FriendStatusStore.getFriendStatus(props.person.UserId))

		local signalState2 = SignalsReact.useSignalState(FriendStatusStore.getIsFriendButtonGrayedOut(props.person.UserId))

		icon = React.useMemo(function()
			if signalState then
				return {
					name = IconName.PersonCheck,
					variant = IconVariant.Filled,
				}
			end
			if signalState2 then
				return {
					name = IconName.Clock,
					variant = IconVariant.Filled,
				}
			end
			return {
				name = IconName.PersonPlus,
				variant = IconVariant.Regular,
			}
		end, { signalState, signalState2 })

		isDisabled = SignalsReact.useSignalState(FriendStatusStore.getIsFriendButtonDisabled(props.person.UserId))

		onActivated = React.useCallback(function()
			personButtonConfig.onActivated(Constants.ANALYTICS.ENTRY_POINT.PEOPLE_CARD)
		end, { personButtonConfig.onActivated })
	end

	local v = if FFlagAddIEMProfilePage
		then React.useCallback(function()
			local hubRef = SettingsHubService.hubRef()
			if hubRef then
				hubRef:SwitchToReactPage(hubRef.PlayerProfilePage, {
					userId = props.person.UserId,
					inspectAvatar = function()
						local playSessionId
						if rbxAnalyticsServiceExposePlaySessionId then
							playSessionId = RbxAnalyticsService:GetPlaySessionId()
						end

						PeopleAnalyticsManager:trackInspectButton(game.GameId, playSessionId, "player_profile")

						GuiService:InspectPlayerFromUserIdWithCtx(props.person.UserId, "playerProfile")
						hubRef:SetVisibility(false)
					end,
					closePage = function()
						hubRef:CloseReactPage()
					end,
				})
			end
		end, {})
		else nil

	local connectButtonBackground
	if FFlagSideSheetOpenPeoplePage then
		connectButtonBackground = if props.isCompactCardLayout
			then nil
			else React.createElement(ConnectButton, {
				person = props.person,
				layoutOrder = 2,
				onStateChanged = onStateChanged,
			})
	else
		connectButtonBackground = React.createElement(View, {
			AutomaticSize = Enum.AutomaticSize.XY,
			LayoutOrder = 2,
			stateLayer = { affordance = StateLayerAffordance.None },
			onStateChanged = onStateChanged,
		}, {
			ConnectButton = React.createElement(IconButton, {
				icon = icon,
				variant = if isDisabled then ButtonVariant.Utility else ButtonVariant.Standard,
				size = InputSize.Medium,
				isDisabled = isDisabled,
				Visible = personButtonConfig.shouldShow(),
				onActivated = onActivated,
			}),
		})
	end

	return React.createElement(View, {
		tag = "row size-full-1400 align-y-center padding-x-small radius-medium",
		LayoutOrder = props.layoutOrder,
		stateLayer = {
			affordance =
				if state or isComponentInputEnded then StateLayerAffordance.None else StateLayerAffordance.Background,
		},
		onActivated = if FFlagAddIEMProfilePage then v else nil,
		ref = ref,
	}, {
		NameContainer = React.createElement(
			View,
			{ tag = "col fill auto-y", LayoutOrder = 1 },
			{
				Name = React.createElement(Text, {
					tag = "size-full-0 auto-y content-emphasis text-title-medium text-align-x-left text-truncate-end padding-right-small",
					Text = text,
					LayoutOrder = 1,
				}),
				Handle = React.createElement(Text, {
					tag = "size-full-0 auto-y content-default text-body-medium text-align-x-left text-truncate-end padding-right-small",
					Text = formatUsername(props.person.Name),
					LayoutOrder = 2,
				}),
			}
		),
		ConnectButtonBackground = connectButtonBackground,
	})
end

return React.memo(CardDetails)