local parent = script.Parent.Parent
local parent2 = parent.Parent

local EventNames = require(script.Parent.EventNames)
local SocialLuaAnalytics = require(parent2.SocialLuaAnalytics)
local Enums = SocialLuaAnalytics.Analytics.Enums
local Contexts = Enums.Contexts
local SubPages = Enums.SubPages
local EventTypes = Enums.EventTypes

local function profileUserId(p)
	return p
end

return {
	[EventNames.RequestFriendship] = {
		context = Contexts.FriendsLanding,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			subpage = SubPages.PlayerContextualMenu,
			btn = "addFriend",
		},
		formatRulesForAdditionalInfo = { profileUserId = profileUserId },
	},
	[EventNames.Unfriend] = {
		context = Contexts.FriendsLanding,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			subpage = SubPages.PlayerContextualMenu,
			btn = "unFriend",
		},
		formatRulesForAdditionalInfo = { profileUserId = profileUserId },
	},
	[EventNames.AcceptFriendRequest] = {
		context = Contexts.FriendsLanding,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			subpage = SubPages.PlayerContextualMenu,
			btn = "acceptFriend",
		},
		formatRulesForAdditionalInfo = { profileUserId = profileUserId },
	},
	[EventNames.IgnoreFriendRequest] = {
		context = Contexts.FriendsLanding,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			subpage = SubPages.PlayerContextualMenu,
			btn = "ignoreFriend",
		},
		formatRulesForAdditionalInfo = { profileUserId = profileUserId },
	},
	[EventNames.BlockPlayer] = {
		context = Contexts.FriendsLanding,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			subpage = SubPages.PlayerContextualMenu,
			btn = "block",
		},
		formatRulesForAdditionalInfo = { profileUserId = profileUserId },
	},
	[EventNames.ReportPlayer] = {
		context = Contexts.FriendsLanding,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			subpage = SubPages.PlayerContextualMenu,
			btn = "report",
		},
		formatRulesForAdditionalInfo = { profileUserId = profileUserId },
	},
	[EventNames.JoinExperience] = {
		context = Contexts.FriendsLanding,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			subpage = SubPages.PlayerContextualMenu,
			btn = "joinUser",
		},
		formatRulesForAdditionalInfo = { profileUserId = profileUserId },
	},
	[EventNames.ViewExperienceDetails] = {
		context = Contexts.FriendsLanding,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			subpage = SubPages.PlayerContextualMenu,
			btn = "viewExperienceDetails",
		},
		formatRulesForAdditionalInfo = { profileUserId = profileUserId },
	},
	[EventNames.ViewPlatformProfile] = {
		context = Contexts.FriendsLanding,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			subpage = SubPages.PlayerContextualMenu,
			btn = "viewPlatformProfile",
		},
		formatRulesForAdditionalInfo = { profileUserId = profileUserId },
	},
}