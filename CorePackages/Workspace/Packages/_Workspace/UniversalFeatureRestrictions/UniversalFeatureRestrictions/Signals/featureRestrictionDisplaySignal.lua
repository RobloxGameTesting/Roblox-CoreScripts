local UniversalFeatureRestrictions = script:FindFirstAncestor("UniversalFeatureRestrictions")
local parent = UniversalFeatureRestrictions.Parent

local Signal = require(parent.AppCommonLib).Signal

local signal = Signal.new()
return signal