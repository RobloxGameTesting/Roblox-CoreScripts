local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local RoduxNetworking = require(parent.RoduxNetworking)
local networkImpl = require(SocialTabsPage.Networking.networkImpl)
local RODUX_KEY = require(SocialTabsPage.Common.Constants).RODUX_KEY

return RoduxNetworking.config({
	keyPath = RODUX_KEY .. ".NetworkStatus",
	networkImpl = networkImpl,
})