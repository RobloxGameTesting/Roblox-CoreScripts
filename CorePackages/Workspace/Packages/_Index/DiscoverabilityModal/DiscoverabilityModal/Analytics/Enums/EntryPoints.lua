local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local SocialLuaAnalytics = dependencies.SocialLuaAnalytics
local Enums = SocialLuaAnalytics.Analytics.Enums
local Contexts = Enums.Contexts

return {
	AddFriends = Contexts.AddFriends,
	HomePage = `{Contexts.HomePage}FriendsSort`,
	HomePageProfile = `{Contexts.HomePage}Profile`,
	SocialTabProfile = `{Contexts.SocialTab}Profile`,
	ContactsList = `{Contexts.ContactImport}FindFriendsBanner`,
}