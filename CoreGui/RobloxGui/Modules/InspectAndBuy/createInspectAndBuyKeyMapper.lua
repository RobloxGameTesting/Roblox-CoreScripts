local function createInspectAndBuyKeyMapper(p)
	return function(p2, ...)
		local text = "inspectAndBuy." .. p2 .. "." .. p

		local count = select("#", ...)
		for i = 1, count do
			text ..= "." .. tostring(select(i, ...))
		end

		return text
	end
end
return createInspectAndBuyKeyMapper