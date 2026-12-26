local AssetService = game:GetService("AssetService")

local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local tryYield = require(Package.util.tryYield)

local RasterUtil = {}

local function orthoProjectCoordinate(vector: Vector3, vector_2: Vector3, vector3: Vector3): Vector2 -- 3 equivalent calls inferred from this helper
	local dot = vector:Dot(vector3)
	local vectorDot = vector_2:Dot(vector3)

	return Vector2.new(dot, vectorDot)
end

local function shouldRenderTriangle(vector: Vector3, vector3: Vector3): boolean -- 2 equivalent calls inferred from this helper
	return vector:Dot(vector3) < 0
end

function RasterUtil.shouldRenderTriangle_UNIT_TEST(vector: Vector3, p: Vector3)
	return shouldRenderTriangle(vector, p) -- inferred equivalent call
end

local function getScreenCoordinatesForTriangle(orderedVerts, size: Vector2, p, position: Vector3, vector3: Vector3)
	local orderedVert = orderedVerts[1]
	local orderedVert2 = orderedVerts[2]
	local orderedVert3 = orderedVerts[3]

	local product = CFrame.new(position):Inverse() * orderedVert
	local product2 = CFrame.new(position):Inverse() * orderedVert2
	local product3 = CFrame.new(position):Inverse() * orderedVert3

	local v = vector3 / 2
	local ratio = (product + v) / vector3
	local ratio2 = (product2 + v) / vector3
	local ratio3 = (product3 + v) / vector3

	local product4 = orthoProjectCoordinate(p.axis1, p.axis2, ratio) * (size - Vector2.new(1, 1)) -- inferred equivalent call
	local product5 = orthoProjectCoordinate(p.axis1, p.axis2, ratio2) * (size - Vector2.new(1, 1)) -- inferred equivalent call
	local product6 = orthoProjectCoordinate(p.axis1, p.axis2, ratio3) * (size - Vector2.new(1, 1)) -- inferred equivalent call

	return product4, product5, product6
end

function RasterUtil.rasterMesh(items, size: Vector2, p, position: Vector3, vector3: Vector3, p2)
	local editableImage = AssetService:CreateEditableImage({ Size = size })

	for _, item in items do
		if not shouldRenderTriangle(item.normal, p.normal) then -- inferred equivalent call
			continue
		end

		local screenCoordinates, v, v2 = getScreenCoordinatesForTriangle(
			item.orderedVerts,
			editableImage.Size,
			p,
			position,
			vector3
		)
		editableImage:DrawTriangle(screenCoordinates, v, v2, Color3.new(1, 1, 1), 0)
		tryYield(p2)
	end

	return editableImage
end

return RasterUtil