local AppChat = script:FindFirstAncestor("AppChat")

local parent = AppChat.Parent

local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local SharedFlags = require(parent.SharedFlags)

local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)
local EnumScreens = require(AppChat.EnumScreens)

local FFlagEnablePartyQuickStartButton = SharedFlags.FFlagEnablePartyQuickStartButton

local Constants = require(AppChat.Constants)
local NavProps = Constants.NavProps

local SquadInviteFriends = require(parent.Squads.SquadInviteFriends)
local SquadInviteFriendsContainer = require(parent.Squads.SquadInviteFriendsContainer)

local SquadInviteFriendsScreen = React.PureComponent:extend("SquadInviteFriendsScreen")

local function navigationOptions(_)
	return {}
end

SquadInviteFriendsScreen.navigationOptions = navigationOptions
function SquadInviteFriendsScreen:init()
	self.wideMode = self.props.navigation.getScreenProps(NavProps.WIDE_MODE, false)

	GetTopBarStore(false).setScreenTopBar(EnumScreens.SquadInviteFriends, {
		headerText = if FFlagEnablePartyQuickStartButton
			then { raw = "Feature.Squads.Action.Add", shouldLocalize = true }
			else nil,
		backButtonEnabled = true,
		systemButtonText = "Feature.Squads.Action.Add",
	})

	function self.onSelectedFriendsChanged(systemButtonEnabled, systemButtonActivated)
		if not self.wideMode then
			return
		end

		GetTopBarStore(false).setScreenTopBar(EnumScreens.SquadInviteFriends, {
			systemButtonEnabled = systemButtonEnabled,
			systemButtonActivated = systemButtonActivated,
		})
	end
end

function SquadInviteFriendsScreen:render()
	return React.createElement(
		if FFlagEnablePartyQuickStartButton then SquadInviteFriendsContainer else SquadInviteFriends,
		{
			participants = self.props.participants,
			onSelectedFriendsChanged = if self.wideMode then self.onSelectedFriendsChanged else nil,
			shouldHideFooterButton = self.wideMode,
		}
	)
end
function SquadInviteFriendsScreen:didMount()
	if self.wideMode then
		self.onSelectedFriendsChanged(false, nil)
	end
end

SquadInviteFriendsScreen = RoactRodux.connect(function(p, p2)
	local param = p2.navigation.getParam("conversationId")
	local conversation = p.ChatAppReducer.Conversations[param]

	return {
		participants = conversation and conversation.participants or nil,
	}
end)(SquadInviteFriendsScreen)
SquadInviteFriendsScreen.navigationOptions = navigationOptions

return SquadInviteFriendsScreen