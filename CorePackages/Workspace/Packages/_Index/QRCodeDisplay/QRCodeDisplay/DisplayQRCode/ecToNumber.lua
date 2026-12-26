local QRCodeDisplay = script:FindFirstAncestor("QRCodeDisplay")
local ECLevels = require(QRCodeDisplay.Common.ECLevels)

return function(p): number?
	return tonumber(p)
end