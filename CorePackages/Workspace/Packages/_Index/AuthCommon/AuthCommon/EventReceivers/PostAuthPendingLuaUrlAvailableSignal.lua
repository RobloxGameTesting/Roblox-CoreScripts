local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Signal = require(parent.AppCommonLib).Signal

return Signal.new()