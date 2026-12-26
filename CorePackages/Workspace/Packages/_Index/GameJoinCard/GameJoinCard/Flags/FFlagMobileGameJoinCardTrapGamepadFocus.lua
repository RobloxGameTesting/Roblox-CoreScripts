local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local FFlagMobileGameJoinCardGamepadSupport = require(parent.SharedFlags).FFlagMobileGameJoinCardGamepadSupport

return game:DefineFastFlag("MobileGameJoinCardTrapGamepadFocus", false) and FFlagMobileGameJoinCardGamepadSupport