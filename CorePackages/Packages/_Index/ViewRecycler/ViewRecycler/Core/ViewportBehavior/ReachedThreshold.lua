local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084

local ReachedThreshold = {}

local function validateNumber(p: number, p2: string) -- 2 equivalent calls inferred from this helper
	assert(p >= 0 and p < math.huge, `{p2} must be a finite non-negative number`)
end

function ReachedThreshold.validate(value, value2: string?)
	local v = value2 or "ReachedThreshold"
	if type(value) == "number" then
		validateNumber(value, v) -- inferred equivalent call
		return
	end
	assert(type(value) == "table", `{v} must be a number or viewport-fraction table`)
	assert(type(value.viewportFraction) == "number", `{v}.viewportFraction must be a number`)
	validateNumber(value.viewportFraction, `{v}.viewportFraction`) -- inferred equivalent call
end

if FFlagViewRecyclerReact084 then
	function ReachedThreshold.equal(a, b): boolean
		if a == b then
			return true
		end
		return type(a) == "table" and type(b) == "table" and a.viewportFraction == b.viewportFraction
	end
end

function ReachedThreshold.resolve(p, p2: number, p3: number)
	local v = p or p3
	if type(v) == "number" then
		return v
	end
	return v.viewportFraction * p2
end

return table.freeze(ReachedThreshold)