local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local enumerate = dependencies.enumerate

return enumerate(script.Name, {
	HomePage_AddFriends = "HomePage_AddFriends",
	HomePage_Carousel_LuaProfile = "HomePage_Carousel_LuaProfile",
	HomePage_Carousel_FriendsLanding = "HomePage_Carousel_FriendsLanding",
	MorePage_FriendsLanding = "MorePage_FriendsLanding",
})