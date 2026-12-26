local DiscoveryHeroUnit = script:FindFirstAncestor("DiscoveryHeroUnit")

local parent = DiscoveryHeroUnit.Parent
local Foundation = require(parent.Foundation)

return {
	HeroNarrowLayout = { Compact = "Compact", Square = "Square", Tall = "Tall" },
}