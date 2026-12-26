local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local resetForSquadLobbyForCompactMode = require(AppChat.Utils.resetForSquadLobbyForCompactMode)
local resetForSquadLobbyForWideMode = require(AppChat.Utils.resetForSquadLobbyForWideMode)

local ArgCheck = require(parent.ArgCheck)
local React = require(parent.React)

local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)
local EnumScreens = require(AppChat.EnumScreens)

local Constants = require(AppChat.Constants)
local NavProps = Constants.NavProps

local QuickStartSquadInviteFriendsContainer = require(parent.Squads.QuickStartSquadInviteFriendsContainer)

local QuickStartSquadInviteFriendsScreen = React.PureComponent:extend("QuickStartSquadInviteFriendsScreen")
function QuickStartSquadInviteFriendsScreen:navigationOptions()
	return { backButtonEnabled = true }
end

function QuickStartSquadInviteFriendsScreen:init()
	self.wideMode = self.props.navigation.getScreenProps(NavProps.WIDE_MODE, false)

	GetTopBarStore(false).setScreenTopBar(EnumScreens.QuickStartSquadInviteFriends, {
		headerText = { raw = "Feature.Squads.Action.Party", shouldLocalize = true },
		backButtonEnabled = true,
		systemButtonText = "Feature.Squads.Action.Start",
	})

	function self.navigateIntoSquadLobby(p)
		local screenProps = self.props.navigation.getScreenProps(NavProps.WIDE_MODE, false)
		local param = self.props.navigation.getParam("partyAttemptId", nil)

		if screenProps then
			resetForSquadLobbyForWideMode(self.props.navigation, p, {
				squadCreateOrJoinAttemptId = param,
			})
		else
			resetForSquadLobbyForCompactMode(self.props.navigation, p, {
				squadCreateOrJoinAttemptId = param,
			})
		end
	end
	function self.onSelectedFriendsChanged(systemButtonEnabled, systemButtonActivated)
		if not self.wideMode then
			return
		end

		GetTopBarStore(false).setScreenTopBar(EnumScreens.QuickStartSquadInviteFriends, {
			systemButtonEnabled = systemButtonEnabled,
			systemButtonActivated = systemButtonActivated,
		})
	end
end

function QuickStartSquadInviteFriendsScreen:render()
	local notNil = ArgCheck.isNotNil(self.props.navigation, "navigation in CreateNewChatScreen")
	local screenProps = notNil.getScreenProps("topBarHeight", 0)
	local screenProps2 = notNil.getScreenProps("wideMode", false)
	local param = self.props.navigation.getParam("partyAttemptId", nil)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, if screenProps2 then -screenProps else 0),
		BackgroundTransparency = 1,
	}, {
		React.createElement(QuickStartSquadInviteFriendsContainer, {
			navigateIntoSquadLobby = self.navigateIntoSquadLobby,
			partyAttemptId = param,
			onSelectedFriendsChanged = self.onSelectedFriendsChanged,
			shouldHideFooterButton = self.wideMode,
		}),
	})
end
function QuickStartSquadInviteFriendsScreen:didMount()
	if self.wideMode then
		self.onSelectedFriendsChanged(false, nil)
	end
end

return QuickStartSquadInviteFriendsScreen