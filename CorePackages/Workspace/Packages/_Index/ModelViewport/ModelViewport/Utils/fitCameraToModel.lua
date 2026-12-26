local ModelViewport = script:FindFirstAncestor("ModelViewport")

local CameraMath = require(ModelViewport.CameraMath)

local function fitCameraToModel(instance, p)
	local cframe, size = instance:GetBoundingBox()
	return CameraMath.fitCameraToBounds(cframe, size, p)
end

return fitCameraToModel