-- 1 of 1 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there

return {
	genFuzzStrings = function(options)
		local function getFuzzStrings()
			local allowedChars = options.allowedChars
			local maxLength = options.maxLength
			local numAllowedChars = #allowedChars

			local numCombinations = 0

			for length = 1, maxLength do
				numCombinations += numAllowedChars ^ length
			end

			coroutine.yield("")

			for combination = 0, numCombinations - 1 do
				local permutation = ""

				local leftOver = combination
				while leftOver >= 0 do
					local reminder = leftOver % numAllowedChars
					permutation = allowedChars[reminder + 1] .. permutation
					leftOver = (leftOver - reminder) / numAllowedChars - 1
				end
				coroutine.yield(permutation)
			end
		end

		return coroutine.wrap(getFuzzStrings)
	end,
}