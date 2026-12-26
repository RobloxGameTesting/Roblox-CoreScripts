local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)

local context = React.createContext(nil)

return { MarqueeScrollContext = context }