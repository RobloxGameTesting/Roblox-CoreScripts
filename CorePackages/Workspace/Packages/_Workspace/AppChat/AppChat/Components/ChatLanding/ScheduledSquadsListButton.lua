local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)

local DomLocators = require(AppChat.Utils.DomLocators)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)

local ScheduledSquadActionEnum = require(parent.Squads.Enums).ScheduledSquadActionEnum

local EventNames = require(parent.SquadsCore.EventNames)
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId

local IconButton = Foundation.IconButton

local ScheduledSquadsListSheet = require(parent.Squads.Components).ScheduledSquadsListSheet

local function ScheduledSquadsListButton(props)
	local squadId = useCurrentSquadId()
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local isOpen, setIsOpen = React.useState(false)

	local onActivated = React.useCallback(function()
		squadExternalContract.fireSquadAnalytics(EventNames.ScheduledSquadAction, {
			actionType = ScheduledSquadActionEnum.ViewSubscribedScheduledSquadsList,
			source = props.source,
			squadId = squadId,
			squadLocation = squadExternalContract.squadLocation,
		})

		setIsOpen(true)
	end, {
		squadId,
		setIsOpen,
		squadExternalContract.fireSquadAnalytics,
		squadExternalContract.squadLocation,
	})

	local onClose = React.useCallback(function()
		setIsOpen(false)
	end, { setIsOpen })

	return React.createElement(React.Fragment, nil, {
		ScheduledSquadsListButton = React.createElement(IconButton, {
			icon = Foundation.Enums.IconName.Calendar,
			LayoutOrder = props.layoutOrder,
			onActivated = onActivated,
			testId = if FFlagDebugAppChatEnableDomLocators
				then DomLocators.chatLandingTopBarIconButton("scheduledSquads")
				else nil,
		}),

		ScheduledSquadsListSheet = React.createElement(ScheduledSquadsListSheet, {
			isOpen = isOpen,
			onClose = onClose,
		}),
	})
end

return ScheduledSquadsListButton