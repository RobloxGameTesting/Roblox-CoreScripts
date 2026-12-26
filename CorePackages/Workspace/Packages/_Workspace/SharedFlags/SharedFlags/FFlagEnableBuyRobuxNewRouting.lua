local FFlagBuyRobuxLatencyIxpEnabled = require(script.Parent.FFlagBuyRobuxLatencyIxpEnabled)

local defineFastFlag = game:DefineFastFlag("EnableBuyRobuxNewRouting2", false)
local defineFastFlag2 = game:DefineFastFlag("EnableBuyRobuxNewRouting3", false)

return (defineFastFlag or defineFastFlag2) and FFlagBuyRobuxLatencyIxpEnabled