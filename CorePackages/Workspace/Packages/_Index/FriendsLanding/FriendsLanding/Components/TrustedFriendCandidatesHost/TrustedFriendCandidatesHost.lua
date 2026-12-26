local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local useNavigation = require(parent.Navigation).useNavigation
local AppPage = require(parent.RobloxAppEnums).AppPage
local sources = require(parent.SocialLuaAnalytics).Analytics.Enums.Sources
local TrustedFriendCandidatesSection = require(parent.TrustedFriendCandidates).TrustedFriendCandidatesSection
local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane
local FFlagFriendsLandingRefreshKeepsFilter = require(parent.SharedFlags).FFlagFriendsLandingRefreshKeepsFilter

local Constants = require(FriendsLanding.Common.Constants)
local EnumScreens = require(FriendsLanding.EnumScreens)

local function TrustedFriendCandidatesHost(props)
	local navigation = useNavigation()

	local onAddPress = React.useCallback(function(userId: string, onRequestSent)
		navigation.push(AppPage.TrustedContactsModal, {
			props = {
				userId = userId,
				source = sources.FriendsLandingTrustedCandidates,
				onRequestSent = onRequestSent,
			},
		})
	end, { navigation })

	local onAcceptPress = React.useCallback(function(userId: string)
		navigation.push(AppPage.TrustedContactsModal, {
			props = {
				userId = userId,
				source = sources.FriendsLandingTrustedCandidates,
			},
		})
	end, { navigation })

	local onRowSelected = React.useCallback(function(detail: string)
		local fn = if FFlagEnableSplitPane then navigation.push else navigation.navigate
		fn(AppPage.ProfilePlatform, {
			detail = detail,
			extraProps = { source = Constants.FriendsLandingTrustedCandidatesSourceName },
		})
	end, { navigation })

	return React.createElement(TrustedFriendCandidatesSection, {
		onAddPress = onAddPress,
		onAcceptPress = onAcceptPress,
		onRowSelected = onRowSelected,
		pageContext = EnumScreens.FriendsLanding,
		layoutOrder = props.layoutOrder,
		refreshSignal = if FFlagFriendsLandingRefreshKeepsFilter then props.refreshSignal else nil,
	})
end

return TrustedFriendCandidatesHost