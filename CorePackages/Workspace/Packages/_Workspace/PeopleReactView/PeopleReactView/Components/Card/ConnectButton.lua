local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local InputSize = Foundation.Enums.InputSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local IconButton = Foundation.IconButton
local View = Foundation.View

local PersonButtonConfigs = require(PeopleReactView.Configs.PersonButtonConfigs)
local useGetPeopleService = require(PeopleReactView.Hooks.useGetPeopleService)

local function ConnectButton(props)
	local FriendStatusStore = useGetPeopleService("FriendStatusStore")
	local Constants = useGetPeopleService("Constants")

	local personButtonConfigs = PersonButtonConfigs(props.person.UserId)

	local personButtonConfig = React.useMemo(function()
		return personButtonConfigs[Constants.PERSON_BUTTONS.ADD_FRIEND]
	end, { personButtonConfigs, Constants.PERSON_BUTTONS.ADD_FRIEND })

	local signalState = SignalsReact.useSignalState(FriendStatusStore.getFriendStatus(props.person.UserId))

	local signalState2 = SignalsReact.useSignalState(FriendStatusStore.getIsFriendButtonGrayedOut(props.person.UserId))

	local icon = React.useMemo(function()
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

	local isDisabled = SignalsReact.useSignalState(FriendStatusStore.getIsFriendButtonDisabled(props.person.UserId))

	local onActivated = React.useCallback(function()
		personButtonConfig.onActivated(Constants.ANALYTICS.ENTRY_POINT.PEOPLE_CARD)
	end, { personButtonConfig.onActivated, Constants.ANALYTICS.ENTRY_POINT.PEOPLE_CARD })

	return React.createElement(View, {
		tag = "auto-xy",
		LayoutOrder = props.layoutOrder,
		stateLayer = { affordance = StateLayerAffordance.None },
		onStateChanged = props.onStateChanged,
	}, {
		ConnectButton = React.createElement(IconButton, {
			icon = icon,
			variant = if isDisabled then ButtonVariant.Utility else ButtonVariant.Standard,
			size = props.size or InputSize.Medium,
			isDisabled = isDisabled,
			Visible = personButtonConfig.shouldShow(),
			onActivated = onActivated,
		}),
	})
end

return React.memo(ConnectButton)