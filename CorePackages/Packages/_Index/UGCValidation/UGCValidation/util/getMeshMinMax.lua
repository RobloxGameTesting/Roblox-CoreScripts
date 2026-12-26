local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local pcallDeferred = require(Package.util.pcallDeferred)

local calculateMinMax = require(Package.util.calculateMinMax)

local function getVerts(p, isServer: boolean?, p2)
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

local function getBoundsInfo(items, scale: Vector3?)
	local minMax
	local v

	for _, item in pairs(items) do
		local v2 = if scale then item * scale else item
		minMax, v = calculateMinMax(minMax, v, v2, v2)
	end
	return minMax, v
end

local function getMeshMinMax(p, p2)
	local isServer = p2.isServer
	local verts, v, items = getVerts(p, isServer, p2)
	if not verts then
		return verts, v
	end

	if not items or #items == 0 then
		return false, { "Mesh: " .. p.fullName .. " contains no verts" }
	end

	local boundsInfo, v2 = getBoundsInfo(items, p.scale)
	return true, nil, boundsInfo, v2
end

return getMeshMinMax