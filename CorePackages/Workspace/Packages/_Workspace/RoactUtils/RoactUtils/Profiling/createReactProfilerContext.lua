local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local types = require(script.Parent.types)

local function createReactProfilerContext()
	return {
		onRender = Signal.new(),
		onCommit = Signal.new(),
	}
end

return createReactProfilerContext