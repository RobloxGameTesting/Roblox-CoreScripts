local parent = script.Parent.Parent

return function(p, flag: boolean, p2: number?)
	if p2 and p2 > 0 then
		return p2
	end
	if flag then
		if p.premiumPrice ~= nil then
			return p.premiumPrice
		end
		return p.price
	end

	return p.price
end