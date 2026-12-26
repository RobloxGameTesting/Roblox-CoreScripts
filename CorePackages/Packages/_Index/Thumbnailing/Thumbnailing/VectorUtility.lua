local VectorUtility = {}

function VectorUtility.Vector3FromXYRotPlusDistance(degrees: number, degrees2: number, p: number): Vector3
	local cframe = CFrame.fromEulerAnglesXYZ(math.rad(degrees), math.rad(degrees2), 0)
	return cframe.LookVector * p
end

function VectorUtility.Vector3FromJson(text: string)
	local v, v2, v3 = unpack(text:split("/"))
	local degrees = tonumber(v)
	local degrees2 = tonumber(v2)
	local number = tonumber(v3)
	if degrees and degrees2 and number then
		return VectorUtility.Vector3FromXYRotPlusDistance(degrees, degrees2, number)
	end
	return Vector3.zero
end

return VectorUtility