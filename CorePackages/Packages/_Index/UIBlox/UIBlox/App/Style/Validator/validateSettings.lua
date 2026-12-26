local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local GetEngineFeatureSafe = require(parent5.UIBlox.Core.Utility.GetEngineFeatureSafe)
local EnablePreferredTextSizeSetting = GetEngineFeatureSafe("EnablePreferredTextSizeSetting")

local t = require(parent5.t)

local strictInterface = t.strictInterface({
	PreferredTransparency = t.optional(t.number),
	ReducedMotion = t.optional(t.boolean),
	PreferredTextSize = if EnablePreferredTextSizeSetting then t.optional(t.enum(Enum.PreferredTextSize)) else nil,

	Scale = t.optional(t.number),
})

return strictInterface