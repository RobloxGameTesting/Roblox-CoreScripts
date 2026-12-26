local PioneerUtils = script:FindFirstAncestor("PioneerUtils")
local parent = PioneerUtils.Parent

local FFlagEnablePioneerLandingPageLayout = require(parent.SharedFlags).FFlagEnablePioneerLandingPageLayout
local isPioneerLaunch = require(script.Parent.isPioneerLaunch)

local function isPioneerLandingPage()
	return FFlagEnablePioneerLandingPageLayout and isPioneerLaunch()
end

return isPioneerLandingPage