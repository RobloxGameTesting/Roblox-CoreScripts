local function makeHttpServiceMock(a, b)
	return {
		RequestInternal = function(_)
			return {
				Start = function(_, callback)
					callback(a, b)
				end,
			}
		end,
	}
end

return makeHttpServiceMock