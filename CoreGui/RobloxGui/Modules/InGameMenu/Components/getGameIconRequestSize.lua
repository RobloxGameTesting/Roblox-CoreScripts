local CorePackages = game:GetService("CorePackages")
local ArgCheck = require(CorePackages.Workspace.Packages.ArgCheck)

local list = { 50, 128, 150, 256, 512 }

return function(p)
	ArgCheck.isNonNegativeNumber(p, "Game Icon Size")

	local len = #list

	for _, item in ipairs(list) do
		if item >= p then
			return item
		end
	end

	return list[len]
end