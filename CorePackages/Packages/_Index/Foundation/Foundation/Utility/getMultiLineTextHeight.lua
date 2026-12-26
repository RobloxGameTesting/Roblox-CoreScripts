local Foundation = script:FindFirstAncestor("Foundation")

local FontScales = require(Foundation.Components.Text.FontScales)

return function(p: number, p2: number, p3: number)
	if p <= 0 or p2 <= 0 then
		return 0
	end

	if p3 <= 1 then
		p3 = 1
	end

	p = math.floor(p)

	local v = 0
	local fontScale = FontScales[Font.fromEnum(Enum.Font.BuilderSans).Family]
	if fontScale ~= nil then
		local difference = p / fontScale * (p3 * fontScale) - p
		v = difference / 2
	end

	local rounded = math.ceil((p2 - 1) * p3 * p)

	local v2 = if v >= 1 then math.ceil(v) else math.floor(v)

	return rounded + p + v2
end