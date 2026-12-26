local Package = script.Parent.Parent
local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local getMeshInfo = require(Package.util.getMeshInfo)
local getMeshMinMax = require(Package.util.getMeshMinMax)
local getExpectedPartSize = require(Package.util.getExpectedPartSize)

local function getRenderMeshScale(p, p2)
	local meshInfo, v, v2 = getMeshInfo(p, Constants.MESH_CONTENT_TYPE.RENDER_MESH, p2)

	if not meshInfo then
		return meshInfo, v
	end

	local meshMinMax, v3, v4, v5 = getMeshMinMax(v2, p2)
	if not meshMinMax then
		return meshMinMax, v3
	end
	local difference = v5 - v4
	local expectedPartSize = getExpectedPartSize(p, p2)
	return true, nil, expectedPartSize / difference
end

return getRenderMeshScale