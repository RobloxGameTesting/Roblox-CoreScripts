local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local SocialCarouselContext = require(script.Parent.SocialCarouselContext)
local React = require(parent.React)

local function useSocialCarouselContext()
	return React.useContext(SocialCarouselContext)
end

return useSocialCarouselContext