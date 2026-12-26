local ImpressionsUtil = {}

function ImpressionsUtil.writeItemAttributes(p, instance, value)
	if not p then
		warn("Impressions schema is nil")
		return
	end

	for k, v in p.mapping do
		local entry = value[k]
		if entry then
			instance:SetAttribute(v.attribute, entry)
		end
	end
end

function ImpressionsUtil.buildSchema(p: string, data)
	local mapping = {}
	local groupBy = data.groupBy

	for _, v in data.mapping do
		local isGrouping = if groupBy then table.find(groupBy, v.out) ~= nil else false

		mapping[v.prop] = {
			attribute = string.format("%s_%s", p, v.prop),
			out = v.out,
			isGrouping = isGrouping,
		}
	end

	if groupBy then
		for _, out in groupBy do
			local flag = false
			for _, v in data.mapping do
				if v.out == out then
					flag = true
				end

				if flag then
					break
				end
			end

			if not flag then
				error(string.format("Impression schema groupBy field '%s' not specified in output mapping", out))
			end
		end
	end

	return {
		mapping = mapping,
		enumMap = data.enumMap,
		surfaceSpecificAnalyticsMetadata = data.surfaceSpecificAnalyticsMetadata,
	}
end

function ImpressionsUtil.packEvents(p, items)
	if not p then
		warn("Impressions schema nil")
		return
	end

	local valuesByKey = {}
	local result = {}

	for k, item in items do
		local attributes = item:GetAttributes()
		local text = ""

		for _, v in p.mapping do
			if v.isGrouping then
				local attribute = attributes[v.attribute]
				text ..= attribute or "_"
			end
		end

		local value = valuesByKey[text] or {}
		valuesByKey[text] = value

		for _, v in p.mapping do
			local attribute = attributes[v.attribute]
			local out = v.out

			if v.isGrouping then
				value[out] = attribute
			else
				local v2 = value[out] or {}
				value[out] = v2
				v2[k] = attribute or ""

				if p.enumMap and p.enumMap[out] then
					v2[k] = p.enumMap[out][attribute]
				end
			end
		end
	end

	for _, value in valuesByKey do
		local byOut = {}
		table.insert(result, byOut)

		for _, v in p.mapping do
			local out = v.out
			local entry = value[out]

			if typeof(entry) == "table" then
				for _, v2 in entry do
					if byOut[out] then
						byOut[out] ..= "," .. tostring(v2)
					else
						byOut[out] = tostring(v2)
					end
				end
			else
				byOut[out] = entry
			end
		end
	end

	return result
end

return ImpressionsUtil