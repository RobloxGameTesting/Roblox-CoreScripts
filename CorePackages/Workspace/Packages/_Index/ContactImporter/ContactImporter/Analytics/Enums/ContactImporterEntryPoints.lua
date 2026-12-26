local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local SocialLuaAnalytics = dependencies.SocialLuaAnalytics
local Enums = SocialLuaAnalytics.Analytics.Enums
local Contexts = Enums.Contexts

return {
	HomePage = `{Contexts.HomePage}FriendsSort`,
	AddFriends = Contexts.AddFriends,
}