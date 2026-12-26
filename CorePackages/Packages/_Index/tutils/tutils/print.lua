-- 2 of 6 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there; others: printKeypair, recurse and 2 more

return function(callback)
	local function makeKeyString(key): string -- 2 equivalent calls inferred from this helper
		if type(key) == "string" then
			return string.format("%s", key)
		end
		return string.format("[%s]", tostring(key))
	end

	local function makeValueString(value): string
		local valueType = type(value)
		if valueType == "string" then
			return string.format("%q", value)
		elseif valueType == "function" or valueType == "table" then
			return string.format("<%s>", tostring(value))
		end
		return string.format("%s", tostring(value))
	end

	local function printKeypair(key, item, text, p) -- 1 equivalent call inferred from this helper
		local keyString = makeKeyString(key) -- inferred equivalent call
		local valueString = makeValueString(item)

		local text2 = p and string.format(" -- %s", p) or ""
		callback(string.format("%s%s = %s,%s", text, keyString, valueString, text2))
	end

	return function(items, text)
		text = text or "  "

		if type(items) ~= "table" then
			error("tutils.Print must be passed a table", 2)
		end

		local set = {}

		local function recurse(items, key, count)
			set[items] = true

			local text2 = string.rep(text, count)
			local text3 = string.rep(text, count + 1)

			if key then
				callback(string.format("%s%s = %s {", text2, makeKeyString(key), makeValueString(items))) -- inferred equivalent call
			else
				callback(string.format("%s%s {", text2, makeValueString(items)))
			end

			for k, item in pairs(items) do
				if type(item) == "table" then
					if set[item] then
						printKeypair(k, item, text3, "Possible cycle")
					else
						recurse(item, k, count + 1)
					end
				else
					printKeypair(k, item, text3) -- inferred equivalent call
				end
			end

			callback(string.format("%s}%s", text2, count > 0 and "," or ""))
		end

		recurse(items, nil, 0)
	end
end