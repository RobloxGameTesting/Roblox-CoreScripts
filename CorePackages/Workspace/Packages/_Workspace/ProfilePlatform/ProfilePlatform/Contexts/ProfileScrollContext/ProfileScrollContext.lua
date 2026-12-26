local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local PeekViewState = require(parent.PeekView).PeekViewState
local FFlagProfileInspectAvatarSlideIn = require(parent.SharedFlags).FFlagProfileInspectAvatarSlideIn
local FFlagProfileInspectAvatarShopChip = require(parent.SharedFlags).FFlagProfileInspectAvatarShopChip
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk

local context = React.createContext({
	scrollY = 0,
	setAbsoluteYPosition = function() end,
	peekViewOpenPercent = 0,
	setPeekViewOpenPercent = function() end,
	isPeekViewFullyOpen = if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip then true else nil,
	setIsPeekViewFullyOpen =
		if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip then function() end else nil,

	setPeekViewState = if FFlagProfilePlatformSeededPymk then function() end else nil,
	requestFullView = if FFlagProfilePlatformSeededPymk then function() end else nil,
})

return context