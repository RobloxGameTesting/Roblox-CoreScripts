local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ReportToDiagByCountryCode = require(parent.Analytics).ReportToDiagByCountryCode

return function(p, p2, p3: number)
	ReportToDiagByCountryCode(p, p2, p3 * 1000, 100)
end