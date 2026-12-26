local Foundation = script:FindFirstAncestor("Foundation")

local DisplacedBehavior = require(Foundation.Providers.ScreenRegion.DisplacedBehavior)
local RegionOrder = require(Foundation.Providers.ScreenRegion.RegionOrder)
local ScreenRegion = require(Foundation.Providers.ScreenRegion.ScreenRegion)
local ScreenRegionKind = require(Foundation.Providers.ScreenRegion.ScreenRegionKind)

return {
	[ScreenRegion.Bottom] = {
		capacity = 1,
		order = RegionOrder.Newest,
		displaced = { [ScreenRegionKind.FloatingBanner] = DisplacedBehavior.Suspend },
		sequential = true,
	},
}