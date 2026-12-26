local PioneerUtils = script:FindFirstAncestor("PioneerUtils")
local parent = PioneerUtils.Parent

local FFlagDebugEnablePioneerUX = require(parent.SharedFlags).FFlagDebugEnablePioneerUX
local PioneerInfo = require(script.Parent.PioneerInfo)

local defineFastFlag = game:DefineFastFlag("EnablePioneerUX", false)

local function isPioneerLaunch()
	return FFlagDebugEnablePioneerUX or defineFastFlag and PioneerInfo.isPioneerApp()
end

return isPioneerLaunch