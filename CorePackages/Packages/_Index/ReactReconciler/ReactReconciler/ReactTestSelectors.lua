local parent = script.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)

local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)
local supportsTestSelectors = ReactFiberHostConfig.supportsTestSelectors

local ReactTestSelectors = {}

local v = {}

function ReactTestSelectors.onCommitRoot()
	if supportsTestSelectors then
		for _, fn in v do
			fn()
		end
	end
end

return ReactTestSelectors