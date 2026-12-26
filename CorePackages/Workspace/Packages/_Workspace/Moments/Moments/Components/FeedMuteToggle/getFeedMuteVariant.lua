local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local FFlagEnableArgus = require(parent.SharedFlags).FFlagEnableArgus
local FStringMomentsFeedMuteVariant = require(Moments.Flags.FStringMomentsFeedMuteVariant)

local dict = {
	PlayButton = "PlayButton",
	UnderMore = "UnderMore",
}

local function getFeedMuteVariant()
	if not FFlagEnableArgus then
		return nil
	end
	return dict[FStringMomentsFeedMuteVariant]
end

return getFeedMuteVariant