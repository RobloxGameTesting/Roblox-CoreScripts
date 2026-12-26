local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local useTimeoutBannerProps = require(script.Parent.useTimeoutBannerProps)
local TimeoutBanner = require(script.Parent.TimeoutBanner)

local function TimeoutBannerContainer(p)
	local timeoutBannerProps = useTimeoutBannerProps(p)
	return React.createElement(TimeoutBanner, timeoutBannerProps)
end

return React.memo(TimeoutBannerContainer)