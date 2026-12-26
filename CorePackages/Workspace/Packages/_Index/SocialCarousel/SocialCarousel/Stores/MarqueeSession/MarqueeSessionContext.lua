local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local React = require(parent.React)

local createMarqueeSessionStore = require(script.Parent.createMarqueeSessionStore)

local context = React.createContext(nil)

return { MarqueeSessionContext = context }