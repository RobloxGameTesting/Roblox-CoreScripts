local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DebugFlags = require(ViewRecycler.Internal.DebugFlags)

local function createDebugLogger(message: string)
	return function(formatString, ...)
		if not DebugFlags.shouldLog then
			return
		end

		if typeof(formatString) == "string" then
			print(`[{message}] {string.format(formatString, ...)}`)
		else
			print(`[{message}]`, formatString(...))
		end
	end
end

return createDebugLogger