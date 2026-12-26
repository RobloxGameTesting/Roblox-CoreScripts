local parent = script.Parent.Parent
local parent2 = parent.Parent

local enumerate = require(parent2.enumerate)

return enumerate(script.Name, {
	RequestFriendship = "RequestFriendship",
	Unfriend = "Unfriend",
	AcceptFriendRequest = "AcceptFriendRequest",
	IgnoreFriendRequest = "IgnoreFriendRequest",
	BlockPlayer = "BlockPlayer",
	ReportPlayer = "ReportPlayer",
	JoinExperience = "JoinExperience",
	ViewExperienceDetails = "ViewExperienceDetails",
	ViewPlatformProfile = "ViewPlatformProfile",
})