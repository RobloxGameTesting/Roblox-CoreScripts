local function resolveRefreshedExpectedPrice(data, p, collectibleItemInstanceId: string?, days: number?)
	local price

	if collectibleItemInstanceId and collectibleItemInstanceId ~= "" then
		if p ~= nil and p.data ~= nil then
			for _, v in ipairs(p.data) do
				if v.collectibleItemInstanceId == collectibleItemInstanceId then
					price = v.price
					break
				end
			end
		end
		if price == nil and data ~= nil then
			price = data.lowestResalePrice
		end
	elseif days and days ~= 0 then
		if data ~= nil and data.timedOptions then
			for _, timedOption in ipairs(data.timedOptions) do
				if timedOption.days == days then
					price = timedOption.price
					break
				end
			end
		end
	elseif data ~= nil then
		price = data.price
	end

	return price
end

return resolveRefreshedExpectedPrice