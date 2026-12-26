local AppChat = script:FindFirstAncestor("AppChat")

local EnumScreens = require(AppChat.EnumScreens)
local parent = AppChat.Parent
local SharedFlags = require(parent.SharedFlags)

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local ModelTypes = require(parent.Squads.ModelTypes)
local SquadLobby = require(parent.Squads.SquadLobby)
local SquadAddFriendsIconButton = require(script.Parent.SquadAddFriendsIconButton)
local RoactNavigation = require(parent.RoactNavigation)

local SquadLobbyScreen = React.PureComponent:extend("SquadLobbyScreen")

local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local withChatPlacementContext = ChatPlacementContext.withChatPlacementContext
local ParentContainerContext = require(AppChat.Contexts.ParentContainer.ParentContainerContext)

local FFlagEnablePartyVoiceChangersInLua = SharedFlags.FFlagEnablePartyVoiceChangersInLua
local FFlagAppChatIxpScreenExposure = require(AppChat.Flags.FFlagAppChatIxpScreenExposure)

local IXPNavigationUtils = require(AppChat.Utils.IXPNavigationUtils)
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)

local squadVoiceChangers = {
	EnumScreens.SquadLobby,
	EnumScreens.SquadInviteFriends,
	EnumScreens.SquadVoiceReportAbuse,
}

if FFlagEnablePartyVoiceChangersInLua then
	table.insert(squadVoiceChangers, EnumScreens.SquadVoiceChangers)
end

local function navigationOptions(options)
	local navigation = options.navigation

	return {
		renderRight = function()
			return React.createElement(SquadAddFriendsIconButton, { navigation = navigation })
		end,
	}
end

function SquadLobbyScreen:init()
	if FFlagAppChatIxpScreenExposure then
		self.ixpSubscription = IXPNavigationUtils.registerExposureOnFocus(self.props.navigation, "Party.PartyLobbyPage")
	else
		self.ixpSubscription = nil
	end

	local navigation = self.props.navigation

	GetTopBarStore(false).setScreenTopBar(EnumScreens.SquadLobby, { backButtonEnabled = true })
	self.state = { isFocused = navigation.isFocused() }

	self.willFocusSubscription = navigation.addListener(RoactNavigation.Events.WillFocus, function()
		self:setState({ isFocused = true })
	end)
	self.didBlurSubscription = navigation.addListener(RoactNavigation.Events.DidBlur, function()
		self:setState({ isFocused = false })
	end)

	self.hasNavigatedAwayFromSquad = false

	function self.navigateToHomePage(_)
		local screenProps = self.props.navigation.getScreenProps("navigateToLuaAppPages", {})

		local screenProp = screenProps[EnumScreens.Home]

		if screenProp then
			screenProp()
		end
	end

	function self.openViewProfile(p: string)
		local screenProps = self.props.navigation.getScreenProps("navigateToLuaAppPages", {})
		local screenProp = screenProps[EnumScreens.ViewUserProfile]
		if screenProp then
			screenProp(p, {})
		end
	end

	function self.openSquadVoiceAbuseReport(reportData)
		self.props.navigation.navigate(EnumScreens.SquadVoiceReportAbuse, { reportData = reportData })
	end

	if FFlagEnablePartyVoiceChangersInLua then
		function self.openSquadVoiceChangers()
			self.props.navigation.navigate(EnumScreens.SquadVoiceChangers)
		end
	end

	function self.navigateToSquadInviteFriends(conversationId)
		self.props.navigation.navigate(EnumScreens.SquadInviteFriends, { conversationId = conversationId })
	end

	function self.navigateAwayFromSquad()
		if self.hasNavigatedAwayFromSquad then
			return
		end

		local dangerouslyGetParent = self.props.navigation._dangerouslyGetParent()
		if dangerouslyGetParent then
			local state = dangerouslyGetParent.state
			if state then
				local index = state.index
				local key
				for i = index, 1, -1 do
					local route = state.routes[i]
					if not table.find(squadVoiceChangers, route.routeName) then
						if key then
							self.hasNavigatedAwayFromSquad = true
							self.props.navigation.goBack(key)
						end
						return
					end

					key = route.key
				end
			end
		end
	end
end

function SquadLobbyScreen:willUnmount()
	if self.ixpSubscription then
		self.ixpSubscription.remove()
	end
	if self.willFocusSubscription then
		self.willFocusSubscription:remove()
	end
	if self.didBlurSubscription then
		self.didBlurSubscription:remove()
	end
end

function SquadLobbyScreen:render()
	return withChatPlacementContext(function(p)
		local isFocused = self.state.isFocused
		local placementInExperience = ChatPlacementContext.isPlacementInExperience(p.chatPlacement)

		if not isFocused then
			return nil
		end

		local function fn(navigateToChat)
			return React.createElement(SquadLobby, {
				navigateToHomePage = self.navigateToHomePage,
				openViewProfile = self.openViewProfile,
				openSquadVoiceAbuseReport = self.openSquadVoiceAbuseReport,
				navigateAwayFromSquad = self.navigateAwayFromSquad,
				navigateToChat = navigateToChat,
				navigateToSquadInviteFriends = self.navigateToSquadInviteFriends,
				openSquadVoiceChangers = if FFlagEnablePartyVoiceChangersInLua then self.openSquadVoiceChangers else nil,

				isInExperience = placementInExperience,
				isWideMode = self.props.isWideMode,
			})
		end

		if placementInExperience then
			return React.createElement(ParentContainerContext.Consumer, {
				render = function(p)
					return fn(function(p2)
						return p.openFriendsChatConversation(p2)
							:andThen(function(p)
								self.navigateAwayFromSquad()
								return p
							end)
					end)
				end,
			})
		end

		return fn(nil)
	end)
end

local WideSquadLobbyScreen = React.PureComponent:extend("WideSquadLobbyScreen")
WideSquadLobbyScreen.navigationOptions = navigationOptions
function WideSquadLobbyScreen:init() end

function WideSquadLobbyScreen:render()
	return React.createElement(SquadLobbyScreen, Cryo.Dictionary.union(self.props, {
		isWideMode = true,
	}))
end
local CompactSquadLobbyScreen = React.PureComponent:extend("CompactSquadLobbyScreen")
CompactSquadLobbyScreen.navigationOptions = navigationOptions
function CompactSquadLobbyScreen:init() end
function CompactSquadLobbyScreen:render()
	return React.createElement(SquadLobbyScreen, Cryo.Dictionary.union(self.props, {
		isWideMode = false,
	}))
end
return {
	WideSquadLobbyScreen = WideSquadLobbyScreen,
	CompactSquadLobbyScreen = CompactSquadLobbyScreen,
}