local MathUtil = {}

function MathUtil.lerp(p: number, p2: number, t: number): number
	return p2 * t + p * (1 - t)
end

function MathUtil.inverseLerp(p: number, p2: number, p3: number): number
	return if p2 - p ~= 0 then (p3 - p) / (p2 - p) else 0
end

function MathUtil.signedPow(value: number, exponent: number): number
	return math.pow(math.abs(value), exponent) * math.sign(value)
end

function MathUtil.log(p: number, p2: number): number
	if p == 10 then
		return math.log10(p2)
	end

	return math.log(p2) / math.log(p)
end

function MathUtil.roundToNearest(p: number, p2: number): number
	return math.round(p / p2) * p2
end

return MathUtil