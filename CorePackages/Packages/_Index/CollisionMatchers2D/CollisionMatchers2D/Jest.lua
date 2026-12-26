local function makeJestCompatible(callback) -- 12 equivalent calls inferred from this helper
	return function(_, ...)
		local result = callback(...)

		return {
			pass = result.pass,
			message = function()
				return result.message
			end,
		}
	end
end

return {
	toBeAbove = makeJestCompatible(require(script.Parent.above)), -- inferred equivalent call
	toBeAlignedHorizontally = makeJestCompatible(require(script.Parent.alignedHorizontally)), -- inferred equivalent call
	toBeAlignedVertically = makeJestCompatible(require(script.Parent.alignedVertically)), -- inferred equivalent call
	toBeBelow = makeJestCompatible(require(script.Parent.below)), -- inferred equivalent call
	toBeInside = makeJestCompatible(require(script.Parent.inside)), -- inferred equivalent call
	toBeInsideAbove = makeJestCompatible(require(script.Parent.insideAbove)), -- inferred equivalent call
	toBeInsideBelow = makeJestCompatible(require(script.Parent.insideBelow)), -- inferred equivalent call
	toBeInsideLeftOf = makeJestCompatible(require(script.Parent.insideLeftOf)), -- inferred equivalent call
	toBeInsideRightOf = makeJestCompatible(require(script.Parent.insideRightOf)), -- inferred equivalent call
	toBeLeftOf = makeJestCompatible(require(script.Parent.leftOf)), -- inferred equivalent call
	toBeRightOf = makeJestCompatible(require(script.Parent.rightOf)), -- inferred equivalent call
	toIntersect = makeJestCompatible(require(script.Parent.intersect)), -- inferred equivalent call
}