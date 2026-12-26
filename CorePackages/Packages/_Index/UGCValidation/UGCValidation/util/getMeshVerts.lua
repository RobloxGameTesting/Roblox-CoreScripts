local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local pcallDeferred = require(Package.util.pcallDeferred)

local function getVerts(p, p2)
	local isServer = p2.isServer

	local success, result = pcallDeferred(function()
		return UGCValidationService:GetEditableMeshVerts(p.editableMesh)
	end, p2)

	if not success then
		local message = "Failed to read mesh: " .. p.fullName
		if isServer then
			error(message)
		end

		return false, { message }
	end
	return true, nil, result
end

return getVerts