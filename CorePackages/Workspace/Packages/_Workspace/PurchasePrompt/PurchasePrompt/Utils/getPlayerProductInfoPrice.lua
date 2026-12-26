local parent = script.Parent.Parent

return function(options, flag)
	if flag then
		if options.PremiumPriceInRobux ~= nil then
			return options.PremiumPriceInRobux
		end
		return options.PriceInRobux or 0
	end

	return options.PriceInRobux or 0
end