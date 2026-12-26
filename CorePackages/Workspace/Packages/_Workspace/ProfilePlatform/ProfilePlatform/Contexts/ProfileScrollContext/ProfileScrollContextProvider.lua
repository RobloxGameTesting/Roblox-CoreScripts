local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useTopBarHeight = RobloxAppHooks.useTopBarHeight
local PeekViewState = require(parent.PeekView).PeekViewState

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local FFlagFixCommunityProfileWideCoverLayout = require(ProfilePlatform.Flags.FFlagFixCommunityProfileWideCoverLayout)
local FFlagProfileInspectAvatarSlideIn = require(parent.SharedFlags).FFlagProfileInspectAvatarSlideIn
local FFlagProfileInspectAvatarShopChip = require(parent.SharedFlags).FFlagProfileInspectAvatarShopChip
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk

local ProfileScrollContext = require(script.Parent.ProfileScrollContext)

local function ProfileScrollContextProvider(p)
	local profileFormFactor = useProfileFormFactor()

	local peekViewOpenPercent, setPeekViewOpenPercent = React.useState(if profileFormFactor.formFactor == Enums.ProfileFormFactor.PeekView then 0 else 1)
	local v, setState
	if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip then
		local state
		state, setState = React.useState(false)

		v = profileFormFactor.formFactor ~= Enums.ProfileFormFactor.PeekView or profileFormFactor.isFullView or state
	end

	local state, setState2, callback
	if FFlagProfilePlatformSeededPymk then
		state, setState2 = React.useState(nil)
		callback = React.useCallback(function()
			setState2(function(p)
				return if p == PeekViewState.Brief then PeekViewState.Full else p
			end)
		end, {})
	end
	local absoluteYPosition, setAbsoluteYPosition = React.useState(0)
	local topBarHeight = useTopBarHeight()

	local scrollY = React.useMemo(function(): number
		local topBarHeight2
		if FFlagFixCommunityProfileWideCoverLayout then
			topBarHeight2 = if profileFormFactor.isFullView or profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide
				then 0
				else topBarHeight
		elseif profileFormFactor.isFullView then
			topBarHeight2 = 0
		else
			topBarHeight2 = topBarHeight
		end

		if profileFormFactor.formFactor == Enums.ProfileFormFactor.PeekView and not profileFormFactor.isFullView then
			topBarHeight2 += 25
		end

		return math.max(topBarHeight2 - absoluteYPosition, 0)
	end, { topBarHeight, absoluteYPosition, profileFormFactor })

	local value = React.useMemo(
		function()
			return {
				scrollY = scrollY,
				setAbsoluteYPosition = setAbsoluteYPosition,
				peekViewOpenPercent = peekViewOpenPercent,
				setPeekViewOpenPercent = setPeekViewOpenPercent,
				isPeekViewFullyOpen =
					if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip then v else nil,

				setIsPeekViewFullyOpen =
					if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip then setState else nil,

				peekViewState = if FFlagProfilePlatformSeededPymk then state else nil,
				setPeekViewState = if FFlagProfilePlatformSeededPymk then setState2 else nil,
				requestFullView = if FFlagProfilePlatformSeededPymk then callback else nil,
			}
		end,
		{
			scrollY,
			setAbsoluteYPosition,
			peekViewOpenPercent,
			setPeekViewOpenPercent,
			v,
			setState,
			if FFlagProfilePlatformSeededPymk then state else nil,
			if FFlagProfilePlatformSeededPymk then setState2 else nil,
			if FFlagProfilePlatformSeededPymk then callback else nil,
		}
	)

	return React.createElement(ProfileScrollContext.Provider, { value = value }, p.children)
end

return ProfileScrollContextProvider