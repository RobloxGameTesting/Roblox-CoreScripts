local formatCaughtError = require(script.Parent.formatCaughtError)

local function reportCaughtError(a, b)
	local message = formatCaughtError(a, b)
	task.spawn(function()
		error(message, 0)
	end)
end

return reportCaughtError