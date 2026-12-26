local parent = script.Parent.Parent
local valueToString = require(script.Parent.valueToString)
local floatEquals = require(parent.util.floatEquals)

local CFrameUtils = {}

function CFrameUtils.fuzzyEq(cframe: CFrame, cframe2: CFrame, p: number?)
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cframe:GetComponents()
	local x2, y2, z2, r00_2, r01_2, r02_2, r10_2, r11_2, r12_2, r20_2, r21_2, r22_2 = cframe2:GetComponents()
	return floatEquals(x, x2, p)
		and floatEquals(y, y2, p)
		and floatEquals(z, z2, p)
		and floatEquals(r00, r00_2, p)
		and floatEquals(r01, r01_2, p)
		and floatEquals(r02, r02_2, p)
		and floatEquals(r10, r10_2, p)
		and floatEquals(r11, r11_2, p)
		and floatEquals(r12, r12_2, p)
		and floatEquals(r20, r20_2, p)
		and floatEquals(r21, r21_2, p)
		and floatEquals(r22, r22_2, p)
end

function CFrameUtils.getRotationString(cframe: CFrame)
	local vector3 = Vector3.new(cframe:ToOrientation())
	vector3 = Vector3.new(math.deg(vector3.X), math.deg(vector3.Y), math.deg(vector3.Z))
	return valueToString(vector3)
end

return CFrameUtils