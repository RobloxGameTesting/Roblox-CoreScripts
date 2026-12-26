local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)

local createTelemetryEmitter = require(script.Parent.createTelemetryEmitter)

return function(p)
	return function(callback)
		assert(type(callback) == "function", "Expect renderCallback to be a function.")

		local function render(callback2)
			local telemetryEmitter = createTelemetryEmitter(callback2)
			return callback(telemetryEmitter)
		end

		return React.createElement(p.Consumer, { render = render })
	end
end