local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local t = require(parent.t)

local function validateInterface(p, p2, flag: boolean?)
	if flag == nil then
		flag = true
	end
	local interface = if flag then t.interface(p2) else t.strictInterface(p2)
	return interface(p)
end

return validateInterface