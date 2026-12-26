local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent
local Chrome = require(parent.Chrome)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View

local VerticalItem = require(InExperienceSideSheet.Components.VerticalItem)
local Constants = require(InExperienceSideSheet.Common.Constants)
local getDidSideSheetOpenWithPeoplePage = require(InExperienceSideSheet.Utils.getDidSideSheetOpenWithPeoplePage)
local shouldShowInviteFriendsInSideSheet = require(InExperienceSideSheet.Utils.shouldShowInviteFriendsInSideSheet)

local SharedFlags = require(parent.SharedFlags)
local FFlagAddInviteFriendsIntegration = SharedFlags.FFlagAddInviteFriendsIntegration
local FFlagHidePeoplePageInviteFriends = SharedFlags.FFlagHidePeoplePageInviteFriends
local Flags = require(InExperienceSideSheet.Flags)
local FFlagKeepSideSheetOpenBesideMenu = Flags.FFlagKeepSideSheetOpenBesideMenu
local FFlagSideSheetOpenPeoplePage = Flags.FFlagSideSheetOpenPeoplePage

local function VerticalList(props)
	local integrationsGetter = props.integrationsGetter
	local signalState = SignalsReact.useSignalState(integrationsGetter)

	local signalState2
	if FFlagSideSheetOpenPeoplePage then
		signalState2 = SignalsReact.useSignalState(getDidSideSheetOpenWithPeoplePage)
	else
		signalState2 = false
	end

	local flag = not (FFlagHidePeoplePageInviteFriends and FFlagAddInviteFriendsIntegration)

	local children = {}
	local layoutOrder = 0

	for _, state in signalState do
		if
			FFlagSideSheetOpenPeoplePage
			and FFlagKeepSideSheetOpenBesideMenu
			and flag
			and state.id == Constants.IntegrationIds.InviteFriends
		then
			continue
		end
		if not shouldShowInviteFriendsInSideSheet(state.id, signalState2, flag) then
			continue
		end

		layoutOrder += 1
		children[state.id] = React.createElement(VerticalItem, {
			integrationId = if FFlagKeepSideSheetOpenBesideMenu then state.id else nil,
			sideSheetOpenBehavior =
				if FFlagKeepSideSheetOpenBesideMenu then state.integration.sideSheetOpenBehavior else nil,

			label = state.integration.label,
			layoutOrder = layoutOrder,
			onActivated = state.activated,
			icon = state.component,
			disableGamepadDirections = {
				right = not props.allowRightFocusEscape,
				left = true,
			},
			firstIntegrationToFocusCallback = if layoutOrder == 1 then props.firstIntegrationToFocusCallback else nil,
		})
	end

	return React.createElement(View, {
		tag = "col gap-small size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, children)
end

return React.memo(VerticalList)