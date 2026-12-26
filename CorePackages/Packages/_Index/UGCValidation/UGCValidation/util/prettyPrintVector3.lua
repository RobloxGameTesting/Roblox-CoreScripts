local texts = {}

local function prettyPrintVector3(vector: Vector3, value: number?): string
	local v = value or 2
	if not texts[v] then
		local text = string.format("%%.%df", v)
		texts[v] = string.format("%s, %s, %s", text, text, text)
	end
	return string.format(texts[v], vector.X, vector.Y, vector.Z)
end

return prettyPrintVector3